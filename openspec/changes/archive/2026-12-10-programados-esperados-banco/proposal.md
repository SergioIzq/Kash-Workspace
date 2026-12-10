Seguimiento: SergioIzq/Kash-Workspace#3

## Why

Cuando un gasto, ingreso o traspaso programado está en una cuenta vinculada al banco, el movimiento puede quedar registrado dos veces: lo crea el programado y lo importa el banco. El emparejado actual solo lo evita si el programado se ejecuta antes, el importe coincide al céntimo y la diferencia es de ±3 días. Fallan los recibos de importe variable, los cargos que llegan antes que el programado y los desfases mayores, y el usuario tiene que revisarlos a mano en cada importación.

## What Changes

- En una cuenta vinculada con conexión sana, cada ocurrencia de un programado deja de crear el movimiento: queda **esperada**, con una ventana de encaje alrededor de su fecha. Crear o esperar se decide al ejecutar, según el estado de la cuenta en ese momento.
- El movimiento del banco que encaja **cumple** la ocurrencia: se crea en Kash con la fecha y el importe del banco y la clasificación del programado. Vale también si llega antes de la fecha prevista; entonces la ejecución posterior no hace nada.
- Si la ventana termina sin que llegue, la ocurrencia queda **vencida** y solo se avisa: no se crea nada.
- Encaje en dos niveles:
  - **Seguro:** se acepta automáticamente, aunque el auto-aceptar esté desactivado. Hace falta que la huella (contraparte aprendida) coincida con el importe dentro del margen, o, si aún no hay huella, importe exacto y una sola candidata.
  - **Dudoso:** va a la bandeja con la sugerencia «¿Es <programado>?».

  Confirmar un encaje enseña la huella al programado. Un movimiento con candidatas esperadas nunca pasa por el auto-aceptar por reglas.
- Nueva opción **importe variable** en el programado, con un margen en %. Sin ella, el importe tiene que coincidir exacto.
- Los traspasos programados se cumplen por cualquiera de sus lados vinculados.
- Deshacer un encaje automático devuelve la ocurrencia a esperada.
- La previsión de saldo no cuenta las ocurrencias cumplidas antes de su fecha.
- El aviso de ejecución pasa a «recibo recibido» o «recibo vencido» en las cuentas vinculadas.
- Si la conexión está caducada o con error, el programado crea el movimiento como hoy, y el emparejado actual lo absorbe cuando el banco vuelve a leer.

## Capabilities

### New Capabilities
- `programados-cuentas-vinculadas`: ciclo de vida de las ocurrencias de un programado en una cuenta vinculada al banco (esperada, cumplida y vencida), encaje con los movimientos del banco, huella, margen de importe, avisos e interacción con la bandeja, el auto-aceptar y la previsión de saldo.

### Modified Capabilities
<!-- Ninguna: no hay specs de banca ni de programados. El comportamiento existente que se toca se describe como ADDED en la capability nueva. -->

## Scope

- Gastos, ingresos y traspasos programados en cuentas con una conexión bancaria sana.
- Encaje en la sincronización y en la bandeja del banco.
- Opción de importe variable en los tres formularios de programados.
- Avisos (email y push) y previsión de saldo.

## Non-goals

- Usar el ID de mandato SEPA o el IBAN del acreedor como huella.
- Cambiar los programados de cuentas sin vincular.
- Recalcular o fusionar los duplicados que ya existen.
- Cargos parciales o fraccionados de un mismo recibo.

## Impact

- **Repos afectados:** `back`, `front`.
- `back`:
  - Dominio de `GastosProgramados`, `IngresosProgramados` y `TraspasosProgramados`: importe variable, margen y huella.
  - Nueva persistencia de las ocurrencias y su migración EF Core.
  - Handlers `Execute*ProgramadoCommandHandler`.
  - `BancaService`: sincronización, bandeja, `AutoAceptarAsync`, `DeshacerAutomaticoAsync` y confirmación.
  - Job diario para las ocurrencias vencidas.
  - Previsión de saldo y avisos.
- `front`:
  - Formularios de los tres programados.
  - Bandeja del banco (`pendientes-banco.page.ts`, `bandeja-banco.service.ts`): sugerencia de programado y encajes automáticos.
  - Avisos.
- API: campos nuevos en los DTO de programados y de la bandeja. No hay cambios incompatibles.
