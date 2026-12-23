Seguimiento: SergioIzq/Kash-Workspace#15

## Why

La API no comprueba siempre de quién es un elemento. Un usuario autenticado que conozca el identificador de un elemento ajeno puede leerlo, modificarlo o borrarlo en la mayoría de entidades, y usar cuentas ajenas en sus movimientos, lo que cambia su saldo. Está confirmado con pruebas en local.

## What Changes

- Leer, modificar o borrar un elemento por su identificador solo funciona si es del usuario. Si no lo es, la respuesta es el mismo 404 que si no existiera.
- Al crear o editar, toda referencia por identificador (categoría, concepto, cuenta, forma de pago, persona, proveedor o cliente) debe existir y ser del usuario. Si no, 404 y no se guarda nada.
- No se puede crear ni modificar a nombre de otro usuario enviando su identificador en la petición.
- **BREAKING:** una referencia con un identificador que no existe se rechaza aunque lleve también un nombre. Hoy se busca o se crea por ese nombre. Enviar solo el nombre sigue funcionando.
- La comprobación está en un único punto, común a todas las entidades.

## Capabilities

### New Capabilities

- `propiedad-datos-usuario`: cada usuario solo accede a sus datos y solo puede relacionarlos entre sí.

### Modified Capabilities

Ninguna.

## Scope

- Categorías, conceptos, cuentas, formas de pago, personas, proveedores, clientes, gastos, ingresos, traspasos, sus programados, inversiones, reglas de categorización, presupuestos, objetivos y gastos compartidos.
- Revisión de los datos existentes en busca de referencias entre usuarios.

## Non-goals

- Cambiar los paquetes `SergioIzq.*.Kernel`.
- Compartir datos entre usuarios.
- Corregir de forma automática los datos que ya estén cruzados: se decide a la vista del resultado de la revisión.
- El error 500 de la consulta de una persona por su identificador.
- El borrado de cuentas con saldo.

## Impact

- Repos afectados: `back`.
- `back`: comprobación común previa a cada operación, y sus tests. Sin migración de base de datos ni endpoints nuevos.
- El frontend no cambia: ya trabaja con elementos del propio usuario.
- Los trabajos programados siguen funcionando con el usuario del movimiento programado.
