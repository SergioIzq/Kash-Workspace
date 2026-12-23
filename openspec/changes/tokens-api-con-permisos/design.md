## Context

Motivación y alcance en `proposal.md`; comportamiento en `specs/token-personal-api/spec.md`.

- El hash del token (SHA-256) y su fecha están en `usuarios.api_token_hash` y `api_token_created_at`. `ApiTokenAuthenticationHandler` busca el usuario por hash en cada petición, sin caché, y emite los mismos claims que el JWT.
- Los controladores usan `[Authorize]` sin políticas con nombre, así que todos pasan por la política por defecto. No hay ninguna comprobación de permisos.
- Las lecturas son `GET` y las escrituras `POST`, `PUT` y `DELETE`. Hay algún `POST` que no guarda datos (`movimientos/previsualizar`, `tickets/leer`).
- `POST /api/gastos` crea por su nombre la categoría, el concepto, el proveedor, la persona, la cuenta o la forma de pago que no encuentra. Si el identificador recibido no existe, prueba con el nombre.
- Las migraciones se aplican al arrancar la API.

## Goals / Non-Goals

**Goals:**
- Un solo punto que decida el permiso, que deniegue por defecto lo que no conoce.
- No cambiar el formato ni el hash de los tokens, para que el existente siga valiendo.

**Non-Goals:**
- Un sistema general de roles o ámbitos.

## Decisions

### D1. Tabla `usuario_api_tokens`

Campos: `id`, `id_usuario` (clave ajena con borrado en cascada), `nombre` (60), `permiso` (`lectura`, `gastos` o `total`), `hash` (único) y `fecha_creacion`. Revocar borra la fila: no hace falta historial, y un token borrado ya no autentica porque el hash se consulta en cada petición.

Sigue el patrón de `NotificacionesEstado` y las suscripciones push: un record de Infrastructure y un servicio con su interfaz en Application. `ApiTokenHash`, `ApiTokenCreatedAt` y `GenerarTokenApi` salen de `Usuario`, junto con el command y la query actuales.

*Descartado:* una lista de tokens en JSON dentro de `usuarios`. No permite el índice único por hash.

### D2. El permiso se comprueba en la política de autorización por defecto

El handler de autenticación añade un claim con el permiso del token. A la política por defecto se le suma un requisito que decide así:

| Credencial | `GET` y `HEAD` | Crear gasto | Resto |
|---|---|---|---|
| Sesión | sí | sí | sí |
| `total` | sí | sí | sí |
| `gastos` | sí | sí | 403 |
| `lectura` | sí | 403 | 403 |

«Crear gasto» se reconoce por un atributo que solo lleva `GastosController.Create`, no por la ruta. Una petición autenticada por token sin claim de permiso, o con uno desconocido, se deniega. Los `POST` que no guardan datos también quedan cerrados a los tokens limitados: ninguna integración los necesita y así la regla no tiene excepciones.

Se amplía la política que ya deja configurada el Kernel, no se sustituye. El handler de token responde al 403 con `application/problem+json` y un texto que dice que al token le falta permiso.

*Descartado:* anotar cada endpoint con el permiso que exige. Son más de cien, y olvidar uno lo dejaría abierto.

Esta regla obliga a que ningún `GET` cambie datos del usuario. Hoy escriben dos, y se acepta porque es mantenimiento interno: `GET banca/conexiones/{id}/sincronizacion` marca como fallida una sincronización atascada y `GET notificaciones/estado` borra estados antiguos.

### D3. Con el permiso `gastos`, solo elementos existentes

Sin esta restricción, un token que «solo crea gastos» podría crear cuentas, categorías y conceptos. Con ese permiso, `Create` responde 403 si algún elemento llega con nombre y sin identificador. Si llegan los dos, ignora el nombre, para que un identificador incorrecto no acabe creando nada. Después comprueba que cada identificador existe y es del usuario; si no, responde con un error de cliente.

`GET /api/gastos/habituales` ya da a una integración las combinaciones que puede usar. La sesión y los tokens `total`, incluido el del Atajo, conservan la creación por nombre.

### D4. Endpoints

| Método y ruta | Uso |
|---|---|
| `GET /api/auth/api-tokens` | Lista: `id`, `nombre`, `permiso`, `creadoEn` |
| `POST /api/auth/api-tokens` | Crea con `nombre` y `permiso`; devuelve además `token`, una sola vez |
| `DELETE /api/auth/api-tokens/{id}` | Revoca; 404 si no es del usuario |

Sustituyen a `/api/auth/api-token`. No se mantiene el `POST` antiguo: su contrato era invalidar el token anterior, que es justo lo que se quiere evitar. Un token `total` puede gestionar tokens, porque equivale a la sesión. Uno limitado puede ver la lista, que es una lectura y no contiene secretos.

### D5. Componente propio en «Mi perfil»

La sección pasa a un componente aparte, como `app-configuracion-banca`, con su propio estado de carga. No usa `authStore.loading`: activa el esqueleto de toda la página y destruiría el formulario a medias. El diálogo que muestra el valor una vez y el botón de copiar se reutilizan.

## Risks / Trade-offs

- [La migración pierde el token del Atajo] → Copia los datos antes de borrar las columnas, y se prueba sobre una copia de la base de datos con un token real.
- [Un `GET` futuro que modifique datos quedaría abierto a los tokens de lectura] → Se documenta la regla junto al requisito de autorización.
- [Un endpoint futuro con una política con nombre se saltaría la comprobación] → Un test recorre los controladores: falla si una acción no es anónima y no usa la política por defecto, o si el atributo de crear gastos aparece en otra acción.
- [Un token `total` filtrado puede crear otros y sobrevivir a su revocación] → Se acepta: ya equivale a la sesión. La lista permite verlos y revocarlos, y las integraciones nuevas usarán tokens limitados.

## Migration Plan

1. Copia de seguridad de la base de datos.
2. Despliegue de `back`. La migración crea la tabla, copia cada hash existente con el nombre «Atajo de iPhone», permiso `total` y su fecha original, y al final elimina las columnas y su índice.
3. Comprobar que el Atajo crea un gasto con su token de siempre.
4. Despliegue de `front`. Entre los dos despliegues, el botón antiguo de crear token muestra su aviso de error; el resto del perfil funciona.

**Vuelta atrás:** la versión anterior necesita las columnas, así que antes hay que revertir la migración. `Down` las recrea y devuelve a cada usuario su token `total` más antiguo. Los limitados nunca se restauran, porque la versión anterior les daría acceso total.
