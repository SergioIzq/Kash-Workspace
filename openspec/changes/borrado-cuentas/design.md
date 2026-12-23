## Context

- `DeleteCommandHandler` (paquete `SergioIzq.Application.Kernel` 0.2.9) borra por defecto una entidad vacía que solo lleva el Id. El flujo es `LoadEntityForDeletionAsync` → `CanDelete` → `DeleteAsync`; `Handle` no es virtual.
- `Cuenta.Saldo` es token de concurrencia desde el commit `5d238e2` (`CuentaConfiguration.cs:37`). La entidad vacía no tiene saldo, el `DELETE` no encuentra la fila y el kernel traduce `DbUpdateConcurrencyException` a 404. Reproducido con SQLite: con el token falla y sin él se borra.
- `CuentaWriteRepository.GetByIdAsync` ya carga la cuenta con tracking, así que el token llega con su valor real.
- El modelo de EF declara `Cascade` de cuenta a gastos, ingresos y traspasos. El esquema real es anterior a las migraciones (la de base está vacía), así que el repo no garantiza qué hace la base de datos.
- `KashDbContext.SaveChangesAsync` convierte todo `Remove` de un movimiento en borrado lógico. Para borrarlo de verdad hace falta `ExecuteDelete`, como hace `PapeleraService.PurgarAsync`.

## Goals / Non-Goals

**Goals:**
- Que el resultado no dependa de si la base de datos borra en cascada o restringe.
- Reutilizar los hooks del kernel y la purga existente.

**Non-Goals:**
- Publicar una versión nueva del kernel.

## Decisions

### 1. Cargar la cuenta real en `LoadEntityForDeletionAsync`
Igual que `DeleteInversionCommandHandler`: `GetByIdAsync` y `null` (404) si no existe o es de otro usuario.

- *Quitar el token de concurrencia:* descartado. Protege el saldo cuando hay dos guardados a la vez.
- *Cambiar el kernel para que cargue siempre la entidad:* arreglaría la causa para cualquier entidad con token, pero hoy `Cuenta` es la única y exige publicar el paquete.

### 2. Comprobar el uso antes de borrar
`ICuentaWriteRepository` expone una consulta que devuelve el error de uso, o ninguno. Mira, en este orden, movimientos, programados y vínculo bancario (`BancaCuentaRecord.CuentaKashId`). El filtro global ya excluye la papelera. Como `CanDelete` es síncrono, el handler hace la consulta al cargar, guarda el resultado y `CanDelete` lo devuelve.

- *Confiar en la clave foránea:* descartado. Si es en cascada, borraría movimientos sin avisar; si restringe, el usuario ve el error de MySQL.
- *Desvincular el banco automáticamente:* descartado. La cuenta vinculada recibe importaciones y conviene que el usuario lo decida. Sin comprobarlo, el vínculo apuntaría a una cuenta inexistente.

El objetivo de ahorro no bloquea: su consulta (`ObjetivoAhorroRepository`) usa `LEFT JOIN` y ya lo trata como un objetivo sin cuenta ligada.

### 3. Purgar la papelera de la cuenta
`IPapeleraService` gana un método que purga los movimientos en la papelera de una cuenta. Comparte con `PurgarAsync` el borrado de movimientos, `movimientos_extra` y tickets; solo cambia el filtro. Se llama desde el handler cuando la cuenta es del usuario y no está en uso.

- *Marcar los movimientos con `Remove`:* no sirve, porque `SaveChangesAsync` lo convierte en borrado lógico.

## Risks / Trade-offs

- [La purga y el borrado de la cuenta van en transacciones distintas: si el segundo falla, la papelera de esa cuenta ya se ha perdido] → Se purga solo después de validar propietario y uso, y son movimientos que el usuario ya había eliminado.
- [Se crea un movimiento entre la comprobación y el borrado] → El movimiento cambia el saldo y el token hace fallar el borrado. El kernel responde 404 en ese caso; la cuenta se conserva y basta con reintentar.
- [La revisión del acceso por id a datos ajenos puede tocar el mismo handler] → Al aplicar, partir de `develop` actualizado y no duplicar la comprobación de propietario.
- [Las pruebas usan SQLite sin claves foráneas] → Comprobar el borrado también contra MySQL antes de pasar a producción.
