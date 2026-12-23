## 1. Backend (back)

### Comprobación común

- [ ] 1.1 Crear `PropiedadBehavior` según D1 y D2, y registrarlo en `AddInfrastructure`
- [ ] 1.2 Repasar los endpoints que no pasan por MediatR y las peticiones con listas de ids, y confirmar que filtran por usuario

### Tests

- [ ] 1.3 Montar los tests con dos usuarios sobre SQLite, con los handlers reales, siguiendo el patrón de `PapeleraTests`
- [ ] 1.4 Leer, modificar y borrar un elemento ajeno da 404 y no cambia la fila, en todas las entidades del alcance; incluir una lectura con la caché ya cargada por el dueño
- [ ] 1.5 Control: el dueño sigue pudiendo crear, leer, modificar y borrar lo suyo
- [ ] 1.6 Cada tipo de referencia ajena se rechaza al crear y al editar, en movimientos, traspasos, programados, conceptos, presupuestos, objetivos y gastos compartidos, sin cambiar saldos
- [ ] 1.7 Id inexistente con nombre se rechaza sin crear nada; solo el nombre sigue creando
- [ ] 1.8 Crear indicando otro usuario se rechaza; editar no cambia el dueño
- [ ] 1.9 Sin sesión, crear desde un programado funciona con el usuario del comando y rechaza referencias ajenas
- [ ] 1.10 Test que recorre las peticiones de Application según D4

### Datos y comprobación final

- [ ] 1.11 Escribir la consulta de solo lectura que busca referencias entre usuarios en todas las tablas del alcance, y probarla en una base de datos local con un caso cruzado
- [ ] 1.12 Compilar la solución y pasar todos los tests
- [ ] 1.13 Comprobar con la API en marcha sobre MySQL local y dos usuarios: lectura, edición y borrado cruzados, traspaso desde una cuenta ajena y ejecución de un programado con Hangfire
