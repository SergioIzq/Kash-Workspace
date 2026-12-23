## 1. Backend (back)

### Datos

- [x] 1.1 Crear el record del token con su configuración EF: tabla `usuario_api_tokens`, índice único por hash y clave ajena a `usuarios` con borrado en cascada
- [x] 1.2 Quitar de `Usuario`, su configuración y su repositorio de lectura el hash, la fecha y la búsqueda por hash
- [x] 1.3 Generar la migración, con la copia de los tokens existentes antes de borrar las columnas y un `Down` que restaure solo tokens `total`
- [ ] 1.4 Probar `Up` y `Down` en una copia local de la base de datos MySQL: un token creado antes de la migración sigue autenticando, y un usuario sin token no recibe ninguno

### Gestión de tokens

- [x] 1.5 Crear el servicio de tokens (listar, crear, revocar y buscar por hash), siempre filtrado por usuario salvo la búsqueda por hash, con validación de nombre y permiso
- [x] 1.6 Sustituir los endpoints `api-token` por `GET`, `POST` y `DELETE /api/auth/api-tokens`, y borrar el command, la query y el DTO antiguos
- [x] 1.7 Tests del servicio: crear no invalida otros tokens, revocar solo afecta al elegido, revocar uno ajeno da 404 y la lista no incluye valor ni hash

### Permisos

- [x] 1.8 Usar el servicio en `ApiTokenAuthenticationHandler`, emitir el claim de permiso y responder al 403 con `application/problem+json`
- [x] 1.9 Añadir el requisito de permiso a la política por defecto, sin perder lo que ya configura el Kernel, y el atributo de crear gastos en `GastosController.Create`
- [x] 1.10 Tests del requisito con la tabla de D2, incluidos el claim ausente y el desconocido
- [x] 1.11 Test que recorra los controladores: toda acción no anónima usa la política por defecto y el atributo de crear gastos solo está en `GastosController.Create`
- [x] 1.12 En `GastosController.Create`, con el permiso `gastos`, exigir identificadores, ignorar nombres y comprobar que los elementos existen y son del usuario
- [x] 1.13 Tests de 1.12: nombre sin identificador, identificador inexistente o ajeno con nombre, y creación por nombre con acceso total
- [x] 1.14 Compilar la solución y pasar los tests
- [ ] 1.15 Comprobar con la API en marcha los tres permisos y un token revocado: consulta, crear gasto, borrar gasto, crear token y revocar token, con sus 200, 401 y 403

## 2. Frontend (front)

- [x] 2.1 Sustituir `generateApiToken` en el servicio y el store de autenticación por las llamadas de listar, crear y revocar, con sus modelos
- [x] 2.2 Crear el componente de «Accesos API» con la lista y sus estados de carga, vacío y error con reintento, y usarlo en `my-profile.page.ts`
- [x] 2.3 Formulario de creación con nombre y permiso, la explicación de cada permiso y solo lectura por defecto
- [x] 2.4 Mover al componente el diálogo que muestra el valor una vez y la copia al portapapeles, sin el aviso de que se invalidan los anteriores
- [x] 2.5 Revocar con confirmación que incluya el nombre del token, y actualizar la lista
- [x] 2.6 Ejecutar `npm run build`
- [x] 2.7 Comprobar en el navegador, en escritorio y móvil: crear con cada permiso, copiar, cancelar y confirmar una revocación, y el fallo de cada llamada

## Notas de cierre

Las tareas 1.4 y 1.15 no se completaron: no había un MySQL local disponible y se decidió seguir sin él. De la migración solo se revisó el SQL generado. Los permisos y los códigos 200, 401, 403 y 404 se probaron por HTTP con SQLite, y la interfaz con una API simulada. Antes de llevar el backend a producción conviene hacer una copia de la base de datos, porque la API aplica la migración al arrancar.
