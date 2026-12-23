Seguimiento: SergioIzq/Kash-Workspace#13

## Why

El aviso de movimientos apuntados a mano que no aparecen en el banco no se puede resolver: «Ocultar» solo pliega la lista y el aviso dura hasta que el movimiento cumple 60 días, aunque el cargo esté en la cuenta. El emparejado automático solo mira los movimientos pendientes, con importe exacto y 3 días de margen, así que un cargo ya aceptado (y por tanto duplicado) o descartado nunca lo quita.

## What Changes

- Cada movimiento del aviso tiene la acción **«Buscar en el banco»**: muestra los movimientos parecidos ya leídos de esa cuenta, también los aceptados y los descartados. Al elegir uno, queda enlazado y confirmado por el banco.
- Si el movimiento elegido ya tiene otro gasto o ingreso en Kash, se avisa del duplicado y el usuario elige cuál conservar. El otro va a la papelera.
- Cada movimiento del aviso tiene la acción **«Ya está verificado»**: deja de avisar en todos los dispositivos, aunque el banco nunca lo envíe. Se puede deshacer justo después.

## Capabilities

### New Capabilities
- `confirmacion-movimientos-banco`: aviso de movimientos apuntados a mano que el banco no confirma, y las formas de resolverlo: enlace con un movimiento del banco, duplicados y verificación manual.

### Modified Capabilities
<!-- Ninguna: el emparejado automático de `programados-cuentas-vinculadas` no cambia. El aviso existente no tiene spec y se describe como ADDED. -->

## Scope

- Gastos e ingresos que aparecen en el aviso de «Nuevos del banco».

## Non-goals

- Ampliar el margen de 3 días o la tolerancia de importe del emparejado automático: podría enlazar por error cargos repetidos.
- Buscar en otras cuentas: si el movimiento está apuntado en la cuenta equivocada, se corrige editándolo.
- Cambiar el importe o la fecha del movimiento de Kash al enlazarlo.
- Detectar duplicados fuera del aviso.
- Confirmar o verificar traspasos: hoy no salen en el aviso.

## Impact

- **Repos afectados:** `back`, `front`.
- `back`: `BancaService`, `BancaController`, una tabla nueva para las verificaciones y su migración EF Core.
- `front`: `pendientes-banco.page.ts`, `bandeja-banco.service.ts` y `banca.service.ts`.
- API: endpoints nuevos bajo `/api/banca/sin-confirmar`. Los actuales no cambian.
- Depende de que `tokens-api-con-permisos` esté fusionado en `back`: los dos changes añaden una migración.
