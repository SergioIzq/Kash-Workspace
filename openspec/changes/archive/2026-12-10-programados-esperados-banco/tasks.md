## 1. Backend (back)

### Dominio y persistencia

- [x] 1.1 Añadir `ImporteVariable`, `MargenImporte` y `Huella` a `GastoProgramado`, `IngresoProgramado` y `TraspasoProgramado`, con métodos para activar el importe variable (validar margen 1–100) y para aprender la huella
- [x] 1.2 Llevar `ImporteVariable` y `MargenImporte` a los comandos, validadores y DTO de creación, edición y consulta de los tres programados
- [x] 1.3 Crear el record `ProgramadoOcurrencia` con su configuración EF e índice único (`TipoProgramado`, `ProgramadoId`, `FechaPrevista`), y la columna `SinEncaje` en `BancaMovimientoRecord`
- [x] 1.4 Generar la migración EF Core y comprobar que los programados existentes quedan con `ImporteVariable = false`

### Reglas de encaje

- [x] 1.5 Implementar el cálculo de la ventana por frecuencia y la normalización de la huella (contraparte, o el patrón sugerido si no la hay), con tests xUnit
- [x] 1.6 Implementar la clasificación de un movimiento del banco frente a sus ocurrencias candidatas (sin candidatas, seguro o dudoso) según huella, importe exacto o margen y unicidad, con tests xUnit de los escenarios de la spec

### Ejecución de programados

- [x] 1.7 Crear `IOcurrenciasProgramadoService` con la decisión crear / esperar / ya cumplida según la salud de la conexión de la cuenta (o de alguna de las dos cuentas en un traspaso), y que resuelva el conflicto del índice único releyendo el estado
- [x] 1.8 Usarlo en los tres `Execute*ProgramadoCommandHandler`: sin crear ni enviar el aviso de creación cuando la ocurrencia queda esperada o ya estaba cumplida

### Banca

- [x] 1.9 Implementar `EncajarEsperadosAsync`: encaje seguro creando el movimiento por la misma vía que `ConfirmarPendientesAsync` con los ids de la clasificación del programado, ocurrencia `cumplida`, `AceptadoAuto` y aprendizaje de la huella
- [x] 1.10 Cubrir los traspasos programados en el encaje: crear el traspaso completo desde cualquiera de sus lados vinculados y comprobar que el emparejado actual absorbe el otro lado
- [x] 1.11 Ejecutar `EncajarEsperadosAsync` en cada sincronización antes del emparejado y del auto-aceptar, y en el endpoint de emparejado de la bandeja
- [x] 1.12 Añadir `ProgramadosCandidatos` a los pendientes de la bandeja y excluir del auto-aceptar los movimientos con candidatas
- [x] 1.13 Nuevos endpoints para confirmar una sugerencia (cumple la ocurrencia y aprende o actualiza la huella) y para rechazarla (marca `SinEncaje`)
- [x] 1.14 Ampliar `DeshacerAutomaticoAsync` para devolver la ocurrencia a `esperada` o `vencida` según su ventana

### Vencimiento, previsión y avisos

- [x] 1.15 Job recurrente diario `programados-vencidos`: marcar vencida y avisar, esperar si no hay lectura posterior a la ventana, o crear como hasta ahora si la conexión no está sana
- [x] 1.16 Excluir las ocurrencias cumplidas de la proyección de programados (previsión de saldo y avisos de próximos)
- [x] 1.17 Avisos «recibo recibido» y «recibo vencido» por email y push
- [x] 1.18 Compilar la solución y pasar los tests

## 2. Frontend (front)

- [x] 2.1 Añadir `importeVariable` y `margenImporte` a los modelos y servicios de los tres programados
- [x] 2.2 Opción «importe variable» con el campo de margen (20 % por defecto) en los formularios de gasto, ingreso y traspaso programado
- [x] 2.3 Añadir `programadosCandidatos` al modelo de pendientes y las llamadas para confirmar y rechazar en `banca.service.ts`
- [x] 2.4 Mostrar «¿Es <programado>?» con las acciones de confirmar y rechazar en `pendientes-banco.page.ts`, y refrescar la bandeja después
- [x] 2.5 Comprobar que los encajes automáticos aparecen en los automáticos recientes y que deshacerlos funciona
- [x] 2.6 Ejecutar `npm run build`
