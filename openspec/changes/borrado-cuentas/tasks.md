## 1. Backend (back)

- [ ] 1.1 Añadir en `Kash.Tests` la prueba que reproduce el fallo: eliminar una cuenta propia con saldo y sin movimientos. Debe fallar con 404 antes del arreglo
- [ ] 1.2 Sobrescribir `LoadEntityForDeletionAsync` en `DeleteCuentaCommandHandler` para cargar la cuenta y validar su propietario (design, decisión 1). La prueba 1.1 pasa
- [ ] 1.3 Añadir a `CuentaErrors` los errores de conflicto por movimientos, programados y vínculo bancario
- [ ] 1.4 Añadir a `ICuentaWriteRepository` y `CuentaWriteRepository` la consulta de uso, y devolver su error desde `CanDelete` (design, decisión 2)
- [ ] 1.5 Extraer de `PapeleraService.PurgarAsync` el borrado común y añadir a `IPapeleraService` la purga por cuenta, incluidos los traspasos en los que es origen o destino (design, decisión 3)
- [ ] 1.6 Llamar a la purga por cuenta desde el handler, solo si la cuenta es del usuario y no está en uso
- [ ] 1.7 Cubrir con pruebas los escenarios de la spec: cuenta ajena e inexistente, cada motivo de 409 (con el traspaso recibido y el programado inactivo) conservando los datos, y papelera propia y de otras cuentas
- [ ] 1.8 Ejecutar `dotnet build Kash/Kash.sln -v q -nologo` y todas las pruebas de `Kash.Tests`
- [ ] 1.9 Comprobar contra MySQL el borrado de una cuenta vacía, de una con movimientos (409 con el motivo) y de una ligada a un objetivo de ahorro, que debe conservarse
