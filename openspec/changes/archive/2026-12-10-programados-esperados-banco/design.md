## Context

- Los tres programados (`GastoProgramado`, `IngresoProgramado`, `TraspasoProgramado`) son una sola entidad cada uno, con `FechaEjecucion` como ancla y `Frecuencia`. Hangfire los ejecuta con un job recurrente por programado, y el handler `Execute*ProgramadoCommandHandler` crea el movimiento con `Fecha = DateTime.Now`. Hoy no existe ninguna entidad por ocurrencia.
- `OcurrenciasProgramado.EnRango` (`GetDashboardCompletoQueryHandler.cs`) ya calcula las fechas de un programado en un rango. Lo usan la previsión de saldo y los avisos.
- La banca vive en `BancaService` (Infrastructure), con records propios (`BancaMovimientoRecord`, `BancaCuentaRecord`, `BancaConexionRecord`). Cada sincronización guarda los pendientes y, si el usuario tiene el auto-aceptar activado, ejecuta `EmparejarPendientesAsync` y después `AutoAceptarAsync`. El front ejecuta el emparejado al abrir la bandeja (`POST /banca/pendientes/emparejar`).
- La descripción del movimiento bancario es «contraparte · concepto». `PatronBanco.Contraparte` extrae la contraparte.

Motivación y alcance: ver `proposal.md`. Comportamiento: ver `specs/programados-cuentas-vinculadas/spec.md`.

## Goals / Non-Goals

**Goals:**
- Una única vía de encaje, usada tanto en la sincronización como al abrir la bandeja.
- No duplicar la lógica de creación de movimientos: el encaje crea por el mismo camino que la confirmación de pendientes, que ya respeta el saldo fijado del banco.
- Que dos procesos concurrentes (la sincronización y Hangfire) no puedan crear dos veces la misma ocurrencia.

**Non-Goals:**
- Generar por adelantado filas para las ocurrencias futuras.
- Cambiar la forma en que Hangfire programa los jobs.

## Decisions

### 1. Ocurrencias persistidas solo cuando tienen estado
Nueva tabla `ProgramadoOcurrencias`, un record de Infrastructure como los de banca, con estos campos: `Id`, `UsuarioId`, `TipoProgramado` (gasto, ingreso o traspaso), `ProgramadoId`, `FechaPrevista` (fecha sin hora), `VentanaDesde`, `VentanaHasta`, `Estado` (`esperada`, `cumplida`, `vencida` o `creada`), `MovimientoKashId` y `BancaMovimientoId`. Tiene un **índice único** en (`TipoProgramado`, `ProgramadoId`, `FechaPrevista`).

Las ocurrencias futuras no existen como fila: las candidatas de un movimiento del banco se calculan al vuelo con `OcurrenciasProgramado.EnRango` sobre su ventana. La fila se crea en tres momentos: cuando Hangfire ejecuta (esperada o creada), cuando el banco la cumple (cumplida, aunque sea antes de su fecha) o cuando vence.

*Alternativa descartada:* generar las ocurrencias de los próximos N días con un job. Obliga a regenerarlas cada vez que se edita, pausa o borra un programado.

### 2. Decisión al ejecutar: un servicio de Application
`IOcurrenciasProgramadoService` (interfaz en Application, implementación en Infrastructure), con un método que recibe el programado y la fecha de hoy y devuelve una de tres respuestas: **crear**, **esperar** o **ya cumplida**. Los tres handlers `Execute*` lo consultan antes de crear. La respuesta «crear» guarda la fila como `creada`, y así el emparejado actual puede absorber después el cargo del banco. Si la inserción choca con el índice único, se relee el estado y se actúa según él.

### 3. Ventana por frecuencia
La ventana va de unos días antes a unos días después de la fecha prevista. Valores iniciales, como constantes ajustables:

| Frecuencia | Días antes | Días después |
|---|---|---|
| Mensual y anual | 5 | 7 |
| Semanal | 2 | 3 |
| Diaria | 0 | 0 |

Cumplen el requisito de no solapar ocurrencias del mismo programado.

### 4. Importe variable y huella en el dominio
Cada programado gana estos campos:
- `ImporteVariable` (bool, `false` por defecto).
- `MargenImporte` (porcentaje, 20 por defecto al activarlo, entre 1 y 100).
- `Huella` (texto opcional).

Los tres van en el dominio, con métodos para activar la opción y para aprender la huella, y viajan en los comandos y DTO de creación y edición.

La huella es `PatronBanco.Contraparte(descripcion)`, normalizada en mayúsculas y sin espacios sobrantes. Si no hay contraparte, se usa `PatronBanco.Sugerido`. Se compara por igualdad sin distinguir mayúsculas.

### 5. Orden en la sincronización y en la bandeja
Nuevo paso `EncajarEsperadosAsync(usuarioId)`, que se ejecuta justo después del emparejado con lo ya registrado (así un recibo apuntado a mano no se crea otra vez; si ese emparejado encaja seguro con una ocurrencia, la ocurrencia queda cumplida sin crear nada) y antes del auto-aceptar:

```
lectura → EmparejarPendientes (lo ya registrado) → EncajarEsperados → AutoAceptar (sin los movimientos con candidatas)
```

- Se ejecuta en cada sincronización, esté o no activado el auto-aceptar, porque el encaje seguro no depende de él.
- El endpoint de emparejado que usa el front al abrir la bandeja lo ejecuta antes del emparejado, así que no hace falta otra llamada.
- Solo son candidatas las ocurrencias cuyo importe encaja o cuya huella coincide: con la ventana sola, casi cualquier cargo de la cuenta tendría candidatas y el auto-aceptar se quedaría sin efecto.
- Los ingresos con interés anual no se esperan: su importe se calcula al ejecutar y no hay nada que encajar.
- En la bandeja, `GetPendientesAsync` añade a cada movimiento sus `ProgramadosCandidatos` (tipo, id, nombre y fecha prevista). `AutoAceptarAsync` excluye los movimientos con candidatas.
- Rechazar la sugerencia marca el movimiento del banco con `SinEncaje`: no se vuelve a sugerir y pasa al flujo normal.

### 6. Creación al cumplir
El encaje crea el movimiento por la misma vía interna que `ConfirmarPendientesAsync` (el creador en bloque), que respeta `SaldoFijadoEn`. Ese creador trabaja con nombres, así que se le pasan los nombres de la clasificación del programado más los ids de persona y cliente. El movimiento del banco queda `aceptado`, con `MovimientoKashId`, y con `AceptadoAuto` si el encaje fue seguro, así que aparece en los automáticos recientes y se puede deshacer. En los traspasos se reutiliza `CrearTraspaso`. El otro lado del traspaso lo absorbe el emparejado actual, que ya trata cada traspaso como salida en el origen y entrada en el destino.

### 7. Vencimiento con un job diario
Nuevo job recurrente `programados-vencidos`, que se ejecuta cada día en hora de Madrid. Recorre las ocurrencias esperadas con `VentanaHasta` anterior a hoy y aplica tres casos:
- Conexión sana y última lectura de la cuenta posterior al final de la ventana: pasa a `vencida` y se avisa.
- Conexión sana, pero sin una lectura posterior al final de la ventana: se espera al día siguiente, porque el cargo aún podría llegar.
- Conexión no sana: se crea el movimiento como hoy y la ocurrencia pasa a `creada`.

### 8. Deshacer
`DeshacerAutomaticoAsync` busca la ocurrencia por `BancaMovimientoId`. La devuelve a `esperada` si `VentanaHasta` aún no ha pasado, o a `vencida` si ya pasó, y vacía su `MovimientoKashId`. La huella aprendida se mantiene.

### 9. Previsión y avisos
- La proyección (`AvisosCalculo.Proyectar` y la previsión de saldo) carga las ocurrencias `cumplida` del rango y se salta sus fechas.
- Los avisos «recibo recibido» y «recibo vencido» usan los servicios de email y push que ya emplea el handler de ejecución.

## Risks / Trade-offs

- [Huella demasiado genérica, como «BIZUM» o «TRANSFERENCIA»] → Con huella, el encaje sigue exigiendo importe en margen y una única candidata. Si hay ambigüedad, cae en la bandeja.
- [El banco cambia la forma de describir al acreedor] → El encaje no es seguro, la sugerencia aparece en la bandeja y, al confirmarla, se actualiza la huella.
- [Hangfire reintenta al día siguiente] → La fecha de la ocurrencia se toma como la de `EnRango` más cercana a hoy, no la de hoy, y el índice único impide un segundo registro.
- [Sincronización y ejecución a la vez] → Índice único y relectura del estado tras el conflicto.
- [Lecturas con pocas horas de margen al final de la ventana] → El vencimiento espera a que haya una lectura posterior al final de la ventana.
- [Proyección más cara, con una consulta más] → Una sola consulta por rango y usuario.

## Migration Plan

1. Migración EF Core: columnas `ImporteVariable`, `MargenImporte` y `Huella` en las tres tablas de programados (valores por defecto que mantienen el comportamiento actual), tabla `ProgramadoOcurrencias`, columna `SinEncaje` en los movimientos del banco.
2. Desplegar el `back` antes que el `front`. Los campos nuevos de la API son opcionales, así que el front actual sigue funcionando.
3. Para volver atrás, se revierte el despliegue del back. Las columnas nuevas no molestan al código anterior. Las ocurrencias `esperada` que queden sin crear se verían como recibos no registrados, pero el emparejado actual los cubre si se aceptan desde la bandeja.

## Open Questions

- Ajustar los días de ventana y el margen por defecto con datos reales después de unas semanas. No cambia ni la spec ni las tareas.
