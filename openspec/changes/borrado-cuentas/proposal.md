Seguimiento: SergioIzq/Kash-Workspace#11

## Why

Desde el 3 de diciembre la API no deja eliminar ninguna cuenta: responde 404 «no encontrada para eliminación» aunque exista, sea del usuario y no tenga movimientos. Además, el borrado no comprueba a quién pertenece la cuenta ni si está en uso.

## What Changes

- Eliminar una cuenta propia que no está en uso vuelve a funcionar.
- Una cuenta de otro usuario responde el mismo 404 que una inexistente.
- Una cuenta en uso no se elimina: la API responde 409 con el motivo. Está en uso si tiene gastos, ingresos o traspasos, si la usa algún programado o si está vinculada a una cuenta del banco.
- Los movimientos que ya están en la papelera no impiden el borrado: se eliminan definitivamente con la cuenta, junto con sus etiquetas y tickets.

## Capabilities

### New Capabilities
- `borrado-cuentas`: condiciones para eliminar una cuenta, respuesta cuando no se puede y destino de los datos relacionados.

### Modified Capabilities
<!-- Ninguna: no hay spec de cuentas. El comportamiento resultante se describe como ADDED. -->

## Scope

- `DELETE /api/cuentas/{id}` y las reglas que aplica.

## Non-goals

- Comprobar el propietario en los demás borrados (categorías, clientes, conceptos, formas de pago, personas, presupuestos, proveedores y reglas). Es un problema de seguridad aparte.
- Eliminar una cuenta con todos sus movimientos, o moverlos a otra.
- Corregir el paquete `SergioIzq.Application.Kernel`.
- Cambiar las claves foráneas de la base de datos.

## Impact

- **Repos afectados:** `back`.
- `back`: `DeleteCuentaCommandHandler`, `CuentaWriteRepository`, `CuentaErrors` y `PapeleraService`, con sus pruebas. Sin migración.
- `front`: sin cambios. Ya muestra el mensaje de error que envía la API.
- API: mismo endpoint. El 409 pasa a llevar un motivo legible.
