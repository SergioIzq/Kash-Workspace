## Context

- `BancaService.GetSinConfirmarAsync` calcula el aviso al vuelo: gastos e ingresos cuyo id no figura en ningún `BancaMovimientoRecord.MovimientoKashId`. No hay ningún estado que el usuario pueda cambiar.
- `EmparejarRegistradosAsync` solo parte de movimientos en estado `pendiente`. Los aceptados y descartados siguen en la tabla, así que se pueden buscar sin volver a llamar al banco.
- `MovimientoKashId` no se limpia al borrar el gasto o ingreso: puede apuntar a uno que ya no existe. Los filtros globales de EF ocultan los que están en la papelera.
- Al aceptar un movimiento con fecha anterior o igual a `SaldoFijadoEn`, el gasto se crea sin mover el saldo. `DeshacerAutomaticoAsync` ya compensa ese caso al borrarlo.

Motivación: ver `proposal.md`. Comportamiento: ver `specs/confirmacion-movimientos-banco/spec.md`.

## Goals / Non-Goals

**Goals:**
- Reutilizar el enlace que ya existe (`MovimientoKashId`), de modo que el aviso y el icono «Confirmado por el banco» funcionen sin cambios.
- Reutilizar el borrado a la papelera y la compensación de saldo actuales.

**Non-Goals:**
- Cambiar el emparejado automático o la sincronización.

## Decisions

### 1. Tabla propia para las verificaciones
Nueva tabla `banca_verificados`, con `id_movimiento_kash` como clave primaria, `id_usuario` y `fecha`. `GetSinConfirmarAsync` excluye esos ids; `GetConfirmadosAsync` no los incluye, porque el banco no los ha confirmado.

Las filas de movimientos borrados son inofensivas y no se limpian; si el movimiento se restaura de la papelera, sigue verificado.

*Alternativas descartadas:* una columna en `gastos` y otra en `ingresos` lleva un asunto de banca a dos entidades de dominio y a sus DTO. Guardarlo en el navegador no vale para otros dispositivos. Un movimiento del banco ficticio falsearía las lecturas y la cobertura.

### 2. Endpoints
| Método y ruta (`/api/banca/sin-confirmar`) | Cuerpo o parámetros | Respuesta |
|---|---|---|
| `GET /{id}/candidatos` | `tipo` | Lista de candidatos, con `duplicado` opcional |
| `POST /{id}/enlazar` | `tipo`, `movimientoBancoId`, `conservar` (`apuntado`, `existente` o vacío) | 200, 404 o 409 |
| `POST /{id}/verificar` | `tipo` | 200 |
| `DELETE /{id}/verificar` | — | 200 |

`tipo` es `gasto` o `ingreso`, como en `ConvertirEnTraspasoAsync`. Todos comprueban que el movimiento es del usuario; si no, 404.

### 3. Márgenes de búsqueda como constantes
15 días y 20 % de importe, constantes junto a las de emparejado. Pueden ser amplios porque aquí decide el usuario. La consulta de candidatos y la validación de `enlazar` comparten el mismo filtro, para que no se pueda enlazar algo que no se ofrecería.

### 4. Enlazar
Sin duplicado: el movimiento del banco pasa a `emparejado`, con `MovimientoKashId` apuntando al gasto o ingreso y `AceptadoAuto = false`. Este último cambio es necesario: si siguiera en los automáticos recientes, «Deshacer» borraría el movimiento apuntado a mano. También copia la categoría y el concepto del movimiento de Kash, como el emparejado automático, para las sugerencias de reglas.

Hay duplicado cuando `MovimientoKashId` apunta a otro gasto o ingreso que todavía existe. El servidor lo vuelve a comprobar al enlazar; si existe y falta `conservar`, responde 409.

### 5. Duplicados
- `conservar = apuntado`: se elimina el existente, se enlaza como en la decisión 4 y las ocurrencias de programados que apuntaban al eliminado pasan a apuntar al conservado.
- `conservar = existente`: se elimina el apuntado. El enlace no cambia.

El borrado usa `DeleteGastoCommand` y `DeleteIngresoCommand`. La compensación de saldo se extrae de `DeshacerAutomaticoAsync` a un método común, que se aplica solo si el eliminado lo creó el banco (movimiento en estado `aceptado`) con fecha anterior o igual a `SaldoFijadoEn`.

El borrado y el enlace van en ese orden, como en `ConvertirEnTraspasoAsync`. Si el enlace falla, el candidato queda sin duplicado y basta con repetir la acción; lo eliminado sigue en la papelera.

### 6. Front
Las dos acciones van en cada fila del aviso, y la búsqueda se abre en un diálogo en la misma página. Tras cada acción se recarga `BandejaBancoService`, que ya alimenta la bandeja, el dashboard y los iconos de confirmado. «Deshacer» la verificación se ofrece en el mensaje posterior; no hay pantalla de verificados.

## Risks / Trade-offs

- [Se elimina un movimiento bueno por error] → Se muestran los dos antes de elegir y el eliminado se recupera desde la papelera.
- [El eliminado se apuntó a mano antes de fijar el saldo con el del banco] → El borrado revierte un importe que el saldo ya no reflejaba. Es lo que ocurre hoy al borrarlo desde Gastos, y «Usar el del banco» lo corrige.
- [Se enlaza con un importe distinto] → El importe distinto se destaca antes de confirmar. Kash conserva el apuntado, y el usuario puede editarlo.
- [Verificar por costumbre oculta un duplicado real] → «Buscar en el banco» es la acción principal y «Ya está verificado», la secundaria.

## Migration Plan

1. Fusionar antes `tokens-api-con-permisos` en `back` y generar la migración sobre el snapshot resultante.
2. La migración solo crea la tabla `banca_verificados`.
3. Desplegar `back` antes que `front`.
4. Para volver atrás, se revierte el despliegue. La tabla nueva no afecta al código anterior; los movimientos verificados volverían al aviso.
