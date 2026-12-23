Seguimiento: SergioIzq/Kash-Workspace#8

## Why

Cada usuario tiene un único token personal de API, con acceso total, y crear otro invalida el anterior. Conectar una segunda integración, como Synap, obliga a romper el Atajo de iPhone o a compartir un token que puede borrar o cambiar cualquier dato.

## What Changes

- Un usuario puede tener varios tokens activos, cada uno con nombre, permiso y fecha de creación. Crear uno no afecta a los demás.
- Cada token se revoca por separado y deja de funcionar al momento.
- Tres permisos, que se eligen al crear el token y no cambian después:
  - **Solo lectura:** consultar datos.
  - **Lectura y crear gastos:** además, registrar gastos con categorías, conceptos, cuentas y formas de pago que ya existen.
  - **Acceso total:** lo mismo que la sesión del usuario.
- El servidor aplica el permiso en todos los endpoints y responde 403 cuando falta. Un endpoint nuevo que escriba queda cerrado a los tokens limitados mientras no se abra expresamente.
- Un token limitado no puede crear ni revocar tokens.
- El token actual se conserva con acceso total y el nombre «Atajo de iPhone»: el Atajo sigue funcionando sin tocarlo.
- «Mi perfil» lista los tokens, permite crear uno eligiendo el permiso y revocarlo con confirmación.
- **BREAKING:** los endpoints del token único (`GET` y `POST /api/auth/api-token`) se sustituyen por los de la lista de tokens. Solo los usa el frontend de Kash.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `token-personal-api`: pasa de un token único con acceso total a varios tokens con nombre, permiso y revocación individual, y cambia su gestión en «Mi perfil».

## Scope

- Creación, listado, revocación y permisos de los tokens en el backend.
- Migración del token existente.
- Sección «Accesos API» de «Mi perfil».

## Non-goals

- Caducidad, fecha de último uso o registro de actividad de los tokens.
- Cambiar el nombre o el permiso de un token ya creado.
- Permisos por entidad (por ejemplo, solo presupuestos) u otros permisos de escritura.
- Cambios en el Atajo de iPhone o en Synap.

## Impact

- Repos afectados: `back` y `front`.
- `back`: tabla nueva con migración de datos, autenticación por token, autorización de todos los endpoints y creación de gastos.
- `front`: página «Mi perfil» y sus llamadas a la API.
- El backend se despliega antes que el frontend.
- Synap depende de este change para leer datos de Kash y para apuntar gastos.
