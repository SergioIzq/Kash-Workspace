# token-personal-api Specification

## Purpose

[BACK] Permite a un usuario autenticado generar un token de API personal de larga duración para autenticar integraciones no interactivas (como un Atajo de iOS) que crean gastos o ingresos sin depender del JWT de sesión, que caduca a las 12 horas.

[FRONT] Permite a un usuario autenticado generar, desde su página de perfil, un token de acceso personal (`kash_pat_...`) para autenticar integraciones externas como el Atajo de iPhone, mostrado una única vez tras generarlo.

## Requirements

### Requirement: [BACK] Generación de token de API personal
El sistema SHALL permitir a un usuario autenticado con su sesión normal (JWT o cookie de sesión), o con un token de acceso total, crear un token de API personal indicando un nombre y un permiso. El valor en texto claro MUST devolverse únicamente en la respuesta de esa creación. El nombre SHALL ser obligatorio, de 60 caracteres como máximo, y el permiso SHALL ser uno de los tres existentes.

#### Scenario: Primera generación de token
- **WHEN** un usuario autenticado que no tiene ningún token de API crea uno con nombre y permiso válidos
- **THEN** el sistema crea el token, lo persiste únicamente como hash y devuelve el valor en claro junto con su nombre, permiso y fecha de creación

#### Scenario: El valor no se puede recuperar después de generarlo
- **WHEN** un usuario consulta sus tokens de API en cualquier momento posterior a su creación
- **THEN** el sistema nunca vuelve a devolver el valor en claro, solo sus metadatos

#### Scenario: Nombre o permiso no válidos
- **WHEN** un usuario intenta crear un token sin nombre, con un nombre de más de 60 caracteres, sin permiso o con un permiso desconocido
- **THEN** el sistema responde con un error de validación y no crea ningún token

### Requirement: [BACK] Autenticación de peticiones mediante token de API
El sistema SHALL aceptar cualquier token de API activo como credencial `Bearer` alternativa al JWT de sesión en los endpoints protegidos, resolviendo su usuario propietario y su permiso.

#### Scenario: Petición autenticada con token de API válido
- **WHEN** una petición a un endpoint protegido incluye un `Bearer` que coincide con un token de API activo y su permiso alcanza
- **THEN** el sistema autentica la petición como el usuario propietario y la procesa con normalidad

#### Scenario: Petición con token de API inválido o inexistente
- **WHEN** una petición a un endpoint protegido incluye un `Bearer` que no es un JWT válido ni coincide con ningún token de API activo
- **THEN** el sistema rechaza la petición como no autenticada

### Requirement: [BACK] Aislamiento entre usuarios
El sistema SHALL validar el token de API exclusivamente contra su propietario, sin permitir que el token de un usuario autentique peticiones en nombre de otro usuario.

#### Scenario: Token de un usuario no autentica como otro usuario
- **WHEN** se usa el token de API válido de un usuario
- **THEN** el sistema únicamente concede acceso a los datos y recursos de ese usuario propietario, nunca de otro

### Requirement: [FRONT] Generar token de acceso desde el perfil
El sistema SHALL ofrecer, en la página "Mi perfil" de un usuario autenticado, una acción para crear un token de acceso personal con un nombre y uno de los tres permisos. El formulario SHALL explicar qué permite cada permiso y proponer solo lectura por defecto.

#### Scenario: Botón visible en el perfil
- **WHEN** el usuario autenticado abre "Mi perfil"
- **THEN** ve una sección "Accesos API" con un botón para crear un token de acceso

#### Scenario: Crear un token
- **WHEN** el usuario escribe un nombre, elige un permiso y confirma el formulario
- **THEN** el sistema crea el token con ese nombre y permiso, muestra su valor y lo añade a la lista

#### Scenario: Formulario incompleto
- **WHEN** el nombre está vacío
- **THEN** el formulario no se puede enviar

### Requirement: [FRONT] Mostrar el token una única vez
El sistema SHALL mostrar el valor del token generado (con prefijo `kash_pat_`) inmediatamente después de crearlo, y SHALL indicar al usuario que no volverá a mostrarse.

#### Scenario: Token generado correctamente
- **WHEN** el backend devuelve un nuevo token de acceso
- **THEN** el sistema muestra el valor completo del token en un diálogo, junto con un aviso de que no se volverá a mostrar

#### Scenario: Cierre del diálogo
- **WHEN** el usuario cierra el diálogo con el token
- **THEN** el sistema no conserva ni vuelve a mostrar el valor del token en ninguna otra pantalla

### Requirement: [FRONT] Copiar el token al portapapeles
El sistema SHALL ofrecer una acción para copiar el token generado al portapapeles del dispositivo mientras el diálogo con el token está abierto.

#### Scenario: Copia exitosa
- **WHEN** el usuario pulsa "Copiar" en el diálogo del token
- **THEN** el valor completo del token queda disponible en el portapapeles del dispositivo

### Requirement: [FRONT] Manejo de errores al generar el token
Si la generación del token falla, el sistema SHALL informar al usuario del error y SHALL dejar la acción de generar disponible para reintentar, sin mostrar ningún valor de token parcial o inválido.

#### Scenario: Fallo en la llamada al backend
- **WHEN** la solicitud de generación de token falla (por ejemplo, error de red o del servidor)
- **THEN** el sistema muestra un aviso de error y no abre el diálogo de token

### Requirement: [BACK] Varios tokens activos por usuario
El sistema SHALL permitir que un usuario tenga varios tokens de API activos a la vez. Crear un token MUST NOT invalidar ni modificar los demás.

#### Scenario: Crear un segundo token
- **WHEN** un usuario con un token activo crea otro
- **THEN** los dos tokens autentican peticiones, cada uno con su propio permiso

### Requirement: [BACK] Listado de tokens sin revelar su valor
El sistema SHALL devolver al usuario autenticado la lista de sus tokens activos, con identificador, nombre, permiso y fecha de creación. La lista MUST NOT incluir el valor de ningún token ni su hash.

#### Scenario: Usuario con varios tokens
- **WHEN** un usuario con dos tokens activos consulta la lista
- **THEN** recibe los dos, con su nombre, permiso y fecha de creación, y sin su valor

#### Scenario: Usuario sin tokens
- **WHEN** un usuario sin tokens activos consulta la lista
- **THEN** recibe una lista vacía

### Requirement: [BACK] Revocación individual
El sistema SHALL permitir a un usuario revocar uno de sus tokens sin afectar a los demás. Un token revocado MUST dejar de autenticar desde la siguiente petición.

#### Scenario: Revocar uno de varios tokens
- **WHEN** un usuario con dos tokens revoca uno
- **THEN** las peticiones con el token revocado se rechazan con 401 y las del otro siguen funcionando

#### Scenario: Revocar un token ajeno o inexistente
- **WHEN** un usuario intenta revocar un identificador que no corresponde a ninguno de sus tokens
- **THEN** el sistema responde 404 y no revoca nada

### Requirement: [BACK] Permisos del token
Cada token SHALL tener uno de estos permisos, y el sistema SHALL aplicarlo en todos los endpoints protegidos:

- **Solo lectura:** únicamente operaciones de consulta.
- **Lectura y crear gastos:** operaciones de consulta y crear un gasto.
- **Acceso total:** el mismo acceso que la sesión del usuario.

Cuando el permiso no alcanza, el sistema MUST responder 403 sin ejecutar la operación. Toda operación que no sea de consulta MUST quedar denegada a los tokens limitados, salvo que se permita expresamente. La sesión normal del usuario MUST NOT verse afectada por estos permisos.

#### Scenario: Consulta con un token de solo lectura
- **WHEN** una petición con un token de solo lectura consulta gastos, presupuestos o notificaciones
- **THEN** el sistema devuelve los mismos datos que con la sesión del usuario

#### Scenario: Escritura con un token de solo lectura
- **WHEN** una petición con un token de solo lectura intenta crear, modificar o borrar cualquier dato, incluido un gasto
- **THEN** el sistema responde 403 y no cambia nada

#### Scenario: Crear un gasto con el permiso de crear gastos
- **WHEN** una petición con un token de lectura y crear gastos registra un gasto válido
- **THEN** el sistema crea el gasto

#### Scenario: Otra escritura con el permiso de crear gastos
- **WHEN** una petición con un token de lectura y crear gastos intenta modificar, borrar o restaurar un gasto, o crear un ingreso, un traspaso o un gasto programado
- **THEN** el sistema responde 403 y no cambia nada

#### Scenario: Token con acceso total
- **WHEN** una petición con un token de acceso total realiza una operación que el usuario puede hacer con su sesión
- **THEN** el sistema la procesa igual que con la sesión

#### Scenario: Token inválido frente a permiso insuficiente
- **WHEN** una petición usa un token inexistente o revocado en una operación de escritura
- **THEN** el sistema responde 401, no 403

### Requirement: [BACK] Crear gastos sin ampliar los catálogos
Un gasto creado con un token de lectura y crear gastos SHALL usar categoría, concepto, cuenta, forma de pago, proveedor y persona que ya existan y sean del usuario, indicados por su identificador. El sistema MUST NOT crear ninguno de esos elementos a partir de un nombre con ese permiso.

#### Scenario: Elementos existentes
- **WHEN** el token crea un gasto con los identificadores de elementos del usuario
- **THEN** el sistema crea el gasto y los catálogos no cambian

#### Scenario: Elemento indicado solo por su nombre
- **WHEN** el token intenta crear un gasto en el que algún elemento llega con nombre y sin identificador
- **THEN** el sistema responde 403 y no crea el gasto ni ningún elemento de catálogo

#### Scenario: Identificador que no es del usuario
- **WHEN** el token intenta crear un gasto con un identificador que no existe o es de otro usuario, aunque también envíe un nombre
- **THEN** el sistema rechaza la petición con un error de cliente y no crea nada

#### Scenario: Acceso total y sesión
- **WHEN** se crea un gasto con la sesión o con un token de acceso total e indicando un concepto nuevo por su nombre
- **THEN** el sistema crea el concepto y el gasto, como hasta ahora

### Requirement: [BACK] Gestión de tokens con un token limitado
El sistema MUST NOT permitir que un token de solo lectura, o de lectura y crear gastos, cree ni revoque tokens, ni siquiera a sí mismo.

#### Scenario: Token limitado que intenta crear otro
- **WHEN** una petición con un token limitado intenta crear un token con cualquier permiso
- **THEN** el sistema responde 403 y no crea ningún token

#### Scenario: Token limitado que intenta revocar
- **WHEN** una petición con un token limitado intenta revocar un token
- **THEN** el sistema responde 403 y todos los tokens siguen activos

### Requirement: [BACK] Conservación del token anterior
El token que un usuario tuviera antes de este cambio SHALL seguir autenticando con el mismo valor y con acceso total. SHALL aparecer en su lista con el nombre «Atajo de iPhone» y su fecha de creación original, y poder revocarse como cualquier otro.

#### Scenario: El Atajo sigue funcionando
- **WHEN** el Atajo de iPhone envía, tras la migración, una petición con el token que ya tenía
- **THEN** el sistema la procesa igual que antes, sin que el usuario cambie nada

#### Scenario: Usuario que no tenía token
- **WHEN** un usuario que nunca generó un token consulta su lista tras la migración
- **THEN** la lista está vacía

### Requirement: [FRONT] Lista de tokens en el perfil
La sección «Accesos API» de «Mi perfil» SHALL mostrar los tokens activos del usuario con su nombre, permiso y fecha de creación.

#### Scenario: Con tokens
- **WHEN** el usuario abre «Mi perfil» y tiene tokens activos
- **THEN** ve cada uno con su nombre, su permiso en lenguaje claro, su fecha de creación y una acción para revocarlo

#### Scenario: Sin tokens
- **WHEN** el usuario abre «Mi perfil» y no tiene tokens
- **THEN** ve un texto que lo indica y la acción de crear uno

#### Scenario: La lista no se puede cargar
- **WHEN** falla la carga de la lista
- **THEN** la sección muestra el error con una acción para reintentar, y el resto del perfil sigue disponible

### Requirement: [FRONT] Revocar un token con confirmación
El sistema SHALL pedir confirmación antes de revocar un token, con su nombre y el aviso de que la integración que lo use dejará de funcionar.

#### Scenario: El usuario confirma
- **WHEN** el usuario pulsa revocar y acepta la confirmación
- **THEN** el token se revoca y desaparece de la lista

#### Scenario: El usuario cancela
- **WHEN** el usuario pulsa revocar y cancela la confirmación
- **THEN** no se llama al backend y el token sigue en la lista

#### Scenario: La revocación falla
- **WHEN** el backend no puede revocar el token
- **THEN** el sistema muestra un aviso de error y el token sigue en la lista
