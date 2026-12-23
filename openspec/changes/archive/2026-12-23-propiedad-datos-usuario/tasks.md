## 1. Backend (back)

### Comprobación común

- [x] 1.1 Crear `PropiedadBehavior` según D1 y D2, y registrarlo en `AddInfrastructure`
- [x] 1.2 Repasar los endpoints que no pasan por MediatR y las peticiones con listas de ids, y confirmar que filtran por usuario

### Tests

- [x] 1.3 Montar los tests con dos usuarios sobre SQLite, con los handlers reales, siguiendo el patrón de `PapeleraTests`
- [x] 1.4 Leer, modificar y borrar un elemento ajeno da 404 y no cambia la fila, en todas las entidades del alcance; incluir una lectura con la caché ya cargada por el dueño
- [x] 1.5 Control: el dueño sigue pudiendo crear, leer, modificar y borrar lo suyo
- [x] 1.6 Cada tipo de referencia ajena se rechaza al crear y al editar, en movimientos, traspasos, programados, conceptos, presupuestos, objetivos y gastos compartidos, sin cambiar saldos
- [x] 1.7 Id inexistente con nombre se rechaza sin crear nada; solo el nombre sigue creando
- [x] 1.8 Crear indicando otro usuario se rechaza; editar no cambia el dueño
- [x] 1.9 Sin sesión, crear desde un programado funciona con el usuario del comando y rechaza referencias ajenas
- [x] 1.10 Test que recorre las peticiones de Application según D4

### Datos y comprobación final

- [ ] 1.11 Escribir la consulta de solo lectura (`revision-datos.sql`) que busca referencias entre usuarios en todas las tablas del alcance, y probarla en MySQL local con un caso cruzado
- [x] 1.12 Compilar la solución y pasar todos los tests
- [ ] 1.13 Comprobar con la API en marcha sobre MySQL local y dos usuarios: lectura, edición y borrado cruzados, traspaso desde una cuenta ajena y ejecución de un programado con Hangfire

### Al archivar (2026-12-23)

Las tareas 1.11 y 1.13 no se completaron. La consulta de revisión se ejecutó en MySQL sin devolver filas, pero el caso cruzado solo se probó en SQLite. Los accesos cruzados por HTTP y la ejecución de un programado se probaron con SQLite y sin Hangfire. El uso normal se comprobó en producción.
