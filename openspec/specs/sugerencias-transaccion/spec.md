# sugerencias-transaccion Specification

## Purpose

[BACK] Exponer, para un concepto dado, la combinación de campos (cuenta, forma de pago, importe y tercero) de la transacción más reciente registrada por el usuario para ese concepto, de modo que un cliente pueda pre-rellenar un formulario de alta sin que el usuario tenga que volver a introducir esos datos.

[FRONT] Pre-rellenar automáticamente cuenta, forma de pago, importe y tercero (proveedor/persona) al seleccionar un concepto ya usado anteriormente, a partir de la transacción más reciente registrada para ese concepto, reduciendo el número de campos que el usuario debe completar a mano en un alta de gasto o ingreso.

## Requirements

### Requirement: [BACK] Consulta de sugerencia de gasto por concepto
El sistema SHALL exponer un endpoint que, dado un `conceptoId` y el usuario autenticado, devuelva los datos del gasto más reciente registrado por ese usuario para ese concepto (cuenta, forma de pago, importe, proveedor, persona, categoría), o una respuesta vacía si no existe ningún gasto previo con ese concepto.

#### Scenario: Concepto con gastos previos
- **WHEN** un usuario autenticado solicita la sugerencia para un `conceptoId` que ya tiene al menos un gasto registrado por ese usuario
- **THEN** el sistema devuelve los datos (cuenta, forma de pago, importe, proveedor, persona, categoría) del gasto más reciente de ese usuario para ese concepto

#### Scenario: Concepto sin gastos previos
- **WHEN** un usuario autenticado solicita la sugerencia para un `conceptoId` que no tiene ningún gasto registrado por ese usuario
- **THEN** el sistema devuelve una respuesta vacía, sin error, indicando que no hay sugerencia disponible

#### Scenario: Aislamiento entre usuarios
- **WHEN** un usuario autenticado solicita la sugerencia para un `conceptoId` que sí tiene gastos registrados, pero pertenecientes a otro usuario
- **THEN** el sistema no devuelve datos de gastos de otros usuarios; se comporta igual que si no hubiera histórico

#### Scenario: Varios gastos del mismo concepto en la misma fecha
- **WHEN** un usuario tiene registrados varios gastos con el mismo `conceptoId` y la misma fecha de transacción
- **THEN** el sistema devuelve el gasto creado más recientemente entre ellos (desempate por momento de creación, no por un criterio arbitrario u orden no determinista)

### Requirement: [BACK] La sugerencia refleja inmediatamente el histórico más reciente
El sistema SHALL calcular la sugerencia a partir del estado actual de los datos en cada solicitud, sin devolver un resultado obsoleto de una transacción creada previamente.

#### Scenario: Sugerencia justo después de crear una transacción
- **WHEN** un usuario crea un gasto (o ingreso) para un concepto y a continuación, en una nueva alta, selecciona ese mismo concepto
- **THEN** la sugerencia devuelta refleja los datos de la transacción que se acaba de crear, sin ningún retraso perceptible por almacenamiento en caché

### Requirement: [BACK] Consulta de sugerencia de ingreso por concepto
El sistema SHALL exponer el endpoint equivalente para ingresos, con el mismo comportamiento que la sugerencia de gasto mostrado en `Requirement: [BACK] Consulta de sugerencia de gasto por concepto`, devolviendo cuenta, forma de pago, importe, cliente y persona del ingreso más reciente para ese concepto.

#### Scenario: Concepto con ingresos previos
- **WHEN** un usuario autenticado solicita la sugerencia de ingreso para un `conceptoId` que ya tiene al menos un ingreso registrado por ese usuario
- **THEN** el sistema devuelve los datos (cuenta, forma de pago, importe, cliente, persona, categoría) del ingreso más reciente de ese usuario para ese concepto

#### Scenario: Varios ingresos del mismo concepto en la misma fecha
- **WHEN** un usuario tiene registrados varios ingresos con el mismo `conceptoId` y la misma fecha de transacción
- **THEN** el sistema devuelve el ingreso creado más recientemente entre ellos (mismo criterio de desempate que gastos)

### Requirement: [BACK] Autenticación requerida
El sistema SHALL requerir un usuario autenticado para consultar la sugerencia de gasto o de ingreso, y SHALL calcular la sugerencia únicamente sobre los datos de ese usuario.

#### Scenario: Solicitud sin autenticar
- **WHEN** se solicita cualquiera de los dos endpoints de sugerencia sin credenciales válidas
- **THEN** el sistema rechaza la solicitud sin devolver datos de ningún usuario

### Requirement: [FRONT] Pre-rellenado de campos al seleccionar un concepto con histórico
Al seleccionar un concepto existente en el formulario de alta de un gasto o ingreso, el sistema SHALL consultar la combinación de campos (cuenta, forma de pago, proveedor o persona según el tipo) de la transacción más reciente registrada por el usuario para ese concepto y ese tipo (gasto/ingreso), y SHALL pre-rellenar con esos valores únicamente los campos del formulario que estén vacíos en ese momento. El importe SHALL NOT pre-rellenarse nunca por esta funcionalidad: el usuario lo introduce siempre a mano, aunque exista un importe registrado en esa transacción histórica.

#### Scenario: Concepto con histórico reciente
- **WHEN** el usuario está creando un gasto nuevo y selecciona un concepto que ya se usó anteriormente en al menos un gasto
- **THEN** el sistema pre-rellena cuenta, forma de pago y (si existía) proveedor o persona con los valores del gasto más reciente registrado para ese concepto, dejando los campos editables; el importe permanece tal cual estuviera (vacío, u con lo que el usuario ya hubiera escrito) para que lo introduzca siempre él mismo

#### Scenario: Concepto sin histórico
- **WHEN** el usuario selecciona un concepto recién creado o que nunca se ha usado en ese tipo de transacción (gasto/ingreso)
- **THEN** el sistema no pre-rellena ningún campo adicional y el formulario se comporta como hoy (campos vacíos, obligatorios)

#### Scenario: El usuario ya había rellenado un campo antes de elegir el concepto
- **WHEN** el usuario ha seleccionado manualmente una cuenta (u otro campo pre-rellenable) antes de elegir el concepto
- **THEN** el sistema no sobrescribe ese campo ya rellenado, aunque exista una sugerencia distinta para el concepto elegido

### Requirement: [FRONT] La sugerencia no aplica en modo edición
Al editar una transacción existente, el sistema SHALL NOT aplicar el pre-rellenado por sugerencia de concepto, para no sobrescribir datos ya guardados del registro que se está editando.

#### Scenario: Edición de un gasto existente
- **WHEN** el usuario abre un gasto ya existente para editarlo y cambia el concepto seleccionado
- **THEN** el sistema no pre-rellena cuenta, forma de pago ni tercero a partir del histórico del nuevo concepto; esos campos conservan los valores actuales del gasto en edición hasta que el usuario los cambie explícitamente (el importe, al no pre-rellenarse nunca por sugerencia, tampoco se ve afectado)

### Requirement: [FRONT] Indicación visual de campo pre-rellenado por sugerencia
Cuando un campo se rellena automáticamente por esta funcionalidad, el sistema SHALL mostrar una indicación visual junto al campo que permita al usuario distinguir un valor sugerido de uno introducido manualmente.

#### Scenario: Campo autocompletado visible como sugerencia
- **WHEN** el sistema pre-rellena la cuenta o la forma de pago a partir del histórico del concepto seleccionado
- **THEN** el campo muestra un indicador (icono con tooltip explicativo) señalando que el valor proviene de un uso anterior de ese concepto, y desaparece si el usuario modifica el valor manualmente
