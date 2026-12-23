## Context

Motivación y alcance en `proposal.md`; comportamiento en `specs/propiedad-datos-usuario/spec.md`.

- Las operaciones por id heredan del Kernel, que solo busca por id: `GetByIdQueryHandler` (con caché `"{Entidad}:{id}"`, sin usuario), `AbsUpdateCommandHandler` y `DeleteCommandHandler`, que borra sin cargar la entidad.
- Las referencias se resuelven en `EntityFinderOrCreatorServices` y, en traspasos, con `IDomainValidator.ExistsAsync`. Solo miran que el id exista.
- Las comprobaciones actuales están repetidas en algunos handlers: inversiones, y lectura y borrado de gastos, ingresos y traspasos.
- `PUT` de gastos e ingresos escribe el usuario de quien llama en la entidad cargada.
- Siete altas y la edición de ingresos programados aceptan `UsuarioId` en el cuerpo.
- Las lecturas van por Dapper; las escrituras, por EF Core.

## Goals / Non-Goals

**Goals:**
- Un único punto que proteja también las operaciones futuras.
- Que olvidar una referencia nueva haga fallar un test.

**Non-Goals:**
- Quitar las comprobaciones que ya tienen algunos handlers: no estorban.

## Decisions

### D1. Un `IPipelineBehavior` de MediatR en Kash

`PropiedadBehavior<TRequest, TResponse>`, en Infrastructure y registrado en `AddInfrastructure`. Se ejecuta antes que el handler y, por tanto, antes de la caché. Comprueba:

1. **Petición por id** (`AbsGetByIdQuery`, `AbsUpdateCommand`, `AbsDeleteCommand`): la entidad `Id` es del usuario.
2. **Referencias:** las propiedades `CategoriaId`, `ConceptoId`, `ProveedorId`, `ClienteId`, `PersonaId`, `FormaPagoId`, `CuentaId`, `CuentaOrigenId` y `CuentaDestinoId`. Las nulas y las vacías se ignoran, porque así llega una referencia solo por nombre.
3. **`UsuarioId`:** si viene informado, coincide con el autenticado.

Si algo falla devuelve `Error.NotFound`, con el mismo texto exista o no el elemento. La consulta va por EF sin seguimiento, así que respeta el filtro de borrado lógico y no interfiere con el handler.

*Descartado:*
- **Filtro global de EF:** no cubre las lecturas con Dapper ni el borrado sin carga.
- **Cambiarlo en el Kernel:** obliga a publicar versión y afecta a sus otros consumidores.
- **Comprobar en cada handler:** es lo que hay hoy, y por eso faltan casos.

### D2. Qué usuario se usa

El de la sesión. Si no hay (trabajos de Hangfire), el `UsuarioId` del comando: así la creación desde un programado también queda comprobada. Sin ninguno de los dos, es una operación interna y pasa: los endpoints siempre exigen autenticación.

### D3. 404 también para un id inexistente con nombre

Tratar distinto un id ajeno y uno inexistente revelaría cuáles existen. Además, un id incorrecto deja de crear elementos sin que el usuario lo pida.

### D4. Un test que vigila las propiedades nuevas

Las referencias se reconocen por nombre. Un test recorre las peticiones de Application y falla si alguna tiene un `Guid` que no sea `Id` de una petición por id, `UsuarioId` o una referencia conocida, salvo una lista explícita de excepciones justificadas, como las que ya filtran por usuario en su repositorio.

## Risks / Trade-offs

- [Hay datos ya cruzados: un programado con una cuenta ajena dejaría de ejecutarse] → Consulta de revisión antes de desplegar (ver Migration Plan).
- [Una consulta más por cada id de la petición] → Son búsquedas por clave primaria, y el alta de un gasto tiene como mucho seis. Se agrupan solo si se nota.
- [Lo que no pasa por MediatR no queda cubierto] → Banca, push y avisos llaman a sus servicios, que ya filtran por usuario. Se repasa en la implementación.
- [El change `tokens-api-con-permisos` comprueba también la propiedad al crear gastos con un token limitado] → Son compatibles. El que llegue segundo reutiliza este punto y quita la comprobación duplicada.

## Migration Plan

1. Ejecutar en producción la consulta de revisión, de solo lectura, y decidir qué hacer con las filas que salgan.
2. Desplegar `back`. No hay migración.
3. Comprobar en producción, con el propio usuario, un alta, una edición y un borrado de gasto, y que el siguiente programado se ejecuta.

**Vuelta atrás:** desplegar la versión anterior. No hay cambios de datos.

**Publicación:** los repos son públicos. La propuesta y el código se publican cuando se vaya a desplegar, para que el fallo no quede descrito mientras sigue abierto en producción.
