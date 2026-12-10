# programados-cuentas-vinculadas Specification

## Purpose

Evita que un gasto, ingreso o traspaso programado se registre dos veces cuando su cuenta está vinculada al banco: en esas cuentas el programado anuncia lo que se espera y el movimiento del banco lo cumple con su fecha e importe reales.

## Requirements

### Requirement: Cuenta vinculada con conexión sana
El sistema SHALL considerar que una cuenta de Kash tiene una conexión sana cuando está vinculada a una cuenta bancaria de una conexión que no está caducada, sigue dentro de su validez y cuya última lectura terminó sin error. Para un traspaso programado, el sistema SHALL evaluarlo por separado en la cuenta de origen y en la de destino.

#### Scenario: Conexión caducada
- **WHEN** la conexión de la cuenta vinculada ha caducado o ha superado su fecha de validez
- **THEN** la cuenta no tiene una conexión sana

#### Scenario: Última lectura con error
- **WHEN** la última lectura de la conexión terminó con error
- **THEN** la cuenta no tiene una conexión sana hasta que una lectura posterior termine sin error

### Requirement: Ejecución de un programado según el estado de la cuenta
Al llegar la fecha de una ocurrencia, el sistema SHALL decidir según el estado de la cuenta en ese momento, no según el que tenía al crear el programado. Si la cuenta (en un traspaso, alguna de sus dos cuentas) tiene una conexión sana, la ocurrencia SHALL quedar esperada y no se crea ningún movimiento. Si no, el sistema SHALL crear el movimiento como hasta ahora. Si la ocurrencia ya estaba cumplida, el sistema SHALL no hacer nada.

#### Scenario: Cuenta sin vincular
- **WHEN** se ejecuta un gasto programado de una cuenta sin vincular
- **THEN** se crea el gasto con los datos del programado, igual que antes de este cambio

#### Scenario: Cuenta vinculada y sana
- **WHEN** se ejecuta un gasto programado de una cuenta vinculada con conexión sana
- **THEN** no se crea ningún gasto y la ocurrencia queda esperada

#### Scenario: Conexión no sana al ejecutar
- **WHEN** se ejecuta un ingreso programado de una cuenta vinculada cuya conexión está caducada
- **THEN** se crea el ingreso con los datos del programado

#### Scenario: El banco llegó antes
- **WHEN** se ejecuta un programado cuya ocurrencia ya se cumplió con un movimiento del banco anterior a su fecha
- **THEN** no se crea ningún movimiento y la ocurrencia sigue cumplida

#### Scenario: Vincular la cuenta después de crear el programado
- **WHEN** un programado creado con la cuenta sin vincular se ejecuta después de vincularla con una conexión sana
- **THEN** la ocurrencia queda esperada

### Requirement: Ventana de encaje
Cada ocurrencia de un programado en una cuenta vinculada con conexión sana SHALL poder cumplirse con un movimiento del banco cuya fecha esté dentro de una ventana que empieza unos días antes de la fecha prevista y termina unos días después. La ventana SHALL ser más corta que el periodo del programado, de forma que dos ocurrencias del mismo programado no se solapen.

#### Scenario: Movimiento dentro de la ventana
- **WHEN** llega del banco un cargo que encaja con un programado mensual y su fecha está dentro de la ventana de la ocurrencia
- **THEN** ese cargo puede cumplir la ocurrencia

#### Scenario: Movimiento fuera de la ventana
- **WHEN** llega del banco un cargo idéntico pero con fecha fuera de la ventana de cualquier ocurrencia
- **THEN** no cumple ninguna ocurrencia y sigue el flujo normal de la bandeja

### Requirement: Importe variable
Los gastos, ingresos y traspasos programados SHALL tener la opción «importe variable» con un margen en porcentaje. Con la opción activada, un movimiento del banco encaja por importe si la diferencia con el importe del programado no supera el margen. Sin ella, el importe tiene que coincidir al céntimo.

#### Scenario: Recibo variable dentro del margen
- **WHEN** un programado de 50,00 € con importe variable y margen del 20 % recibe del banco un cargo de 53,27 €
- **THEN** el importe encaja

#### Scenario: Importe fijo distinto
- **WHEN** un programado de 9,99 € sin importe variable recibe del banco un cargo de 12,99 €
- **THEN** el importe no encaja

### Requirement: Encaje seguro automático
El sistema SHALL cumplir una ocurrencia automáticamente, aunque el auto-aceptar del usuario esté desactivado, en dos casos. El primero: el movimiento del banco es de la misma cuenta y tipo, está en la ventana, su contraparte coincide con la huella aprendida del programado, su importe encaja y no hay otra ocurrencia candidata. El segundo: el programado aún no tiene huella, el importe coincide al céntimo y la ocurrencia es la única candidata. Al cumplirla, el sistema SHALL crear el movimiento en Kash con la fecha y el importe del banco y la clasificación del programado (concepto, categoría, proveedor o cliente, persona, forma de pago y descripción). Si el programado no tenía huella, el sistema SHALL aprenderla de la contraparte del movimiento.

#### Scenario: Encaje con huella
- **WHEN** llega del banco «IBERDROLA» por 53,27 € y hay una ocurrencia esperada del programado «Luz», con huella «IBERDROLA» e importe variable
- **THEN** se crea un gasto de 53,27 € con la fecha del banco y la clasificación de «Luz», y la ocurrencia queda cumplida

#### Scenario: Primer encaje sin huella
- **WHEN** un programado sin huella tiene una única ocurrencia candidata y llega del banco un cargo con exactamente su importe
- **THEN** la ocurrencia se cumple automáticamente y el programado guarda la contraparte del cargo como huella

#### Scenario: Auto-aceptar desactivado
- **WHEN** un usuario con el auto-aceptar desactivado recibe un movimiento que encaja de forma segura
- **THEN** la ocurrencia se cumple igualmente sin pasar por la bandeja

### Requirement: Encaje dudoso en la bandeja
Si un movimiento del banco tiene al menos una ocurrencia esperada candidata (misma cuenta y tipo, dentro de la ventana, y con el importe en margen o la huella coincidente) pero no cumple las condiciones de encaje seguro, el sistema SHALL dejarlo en la bandeja con la sugerencia de las ocurrencias candidatas. El usuario SHALL poder confirmar una: entonces se cumple como en el encaje seguro y el programado aprende o actualiza su huella. También SHALL poder rechazarla: entonces el movimiento sigue el flujo normal de la bandeja.

#### Scenario: Dos suscripciones con el mismo importe
- **WHEN** hay dos programados sin huella de 9,99 € en la misma cuenta y llega del banco un cargo de 9,99 €
- **THEN** el cargo queda en la bandeja con los dos programados como sugerencia y no se crea nada automáticamente

#### Scenario: Confirmar la sugerencia
- **WHEN** el usuario confirma que el cargo de la bandeja es la ocurrencia del programado sugerido
- **THEN** la ocurrencia queda cumplida, se crea el movimiento con la clasificación del programado y el programado guarda la huella

### Requirement: Prioridad sobre las reglas y el auto-aceptar
El sistema SHALL emparejar primero los movimientos del banco con lo ya registrado en Kash y, después, intentar el encaje con ocurrencias esperadas, siempre antes de aplicar las reglas de categorización y el auto-aceptar. Si un movimiento del banco se empareja con un movimiento ya registrado y encaja de forma segura con una ocurrencia esperada, el sistema SHALL marcar esa ocurrencia cumplida sin crear nada. Un movimiento del banco con alguna ocurrencia esperada candidata SHALL quedar excluido del auto-aceptar por reglas.

#### Scenario: Regla que también clasifica el cargo
- **WHEN** llega un cargo con encaje dudoso con un programado y además una regla del usuario lo clasifica, con el auto-aceptar activado
- **THEN** el cargo no se crea automáticamente por la regla y queda en la bandeja con la sugerencia del programado

### Requirement: Ocurrencia vencida
Los ingresos programados con interés anual (cuentas remuneradas) quedan fuera de este comportamiento: se crean siempre al ejecutarse. Cuando termina la ventana de una ocurrencia esperada sin que haya llegado el movimiento, el sistema SHALL marcarla vencida y avisar al usuario sin crear ningún movimiento. Si la cuenta ya no tiene una conexión sana al terminar la ventana, el sistema SHALL crear el movimiento con los datos del programado, como hasta ahora.

#### Scenario: El recibo no llega
- **WHEN** termina la ventana de una ocurrencia esperada sin movimiento del banco que encaje y la conexión sigue sana
- **THEN** la ocurrencia queda vencida, no se crea ningún gasto y el usuario recibe un aviso «recibo vencido»

#### Scenario: La conexión caducó durante la ventana
- **WHEN** termina la ventana de una ocurrencia esperada y la conexión de la cuenta ha caducado entretanto
- **THEN** se crea el movimiento con los datos del programado

### Requirement: Traspasos programados en cuentas vinculadas
Un traspaso programado con alguna cuenta vinculada con conexión sana SHALL quedar esperado. El primer movimiento del banco que encaje por cualquiera de sus lados vinculados SHALL cumplirlo creando el traspaso completo, con el importe y la fecha del banco. Si las dos cuentas están vinculadas, el movimiento del otro lado SHALL emparejarse con ese traspaso en vez de crear nada nuevo.

#### Scenario: Ambas cuentas vinculadas
- **WHEN** llega primero la salida de la cuenta de origen y después la entrada en la de destino de un traspaso programado
- **THEN** la salida crea el traspaso y la entrada se empareja con él

#### Scenario: Solo el origen vinculado
- **WHEN** llega la salida de la cuenta de origen vinculada y la cuenta de destino no está vinculada
- **THEN** se crea el traspaso completo entre las dos cuentas

### Requirement: Deshacer un encaje automático
Al deshacer un encaje automático, el sistema SHALL eliminar el movimiento creado, devolver el movimiento del banco a la bandeja sin auto-aceptar y devolver la ocurrencia a esperada, si su ventana sigue abierta, o a vencida, si ya terminó.

#### Scenario: Deshacer dentro de la ventana
- **WHEN** el usuario deshace un encaje automático cuya ventana sigue abierta
- **THEN** el movimiento creado desaparece, el cargo vuelve a la bandeja y la ocurrencia vuelve a estar esperada

### Requirement: Previsión de saldo con ocurrencias cumplidas
La previsión de saldo SHALL proyectar las ocurrencias esperadas y futuras de los programados, y SHALL excluir las que ya se han cumplido.

#### Scenario: Recibo cobrado antes de su fecha
- **WHEN** una ocurrencia prevista para dentro de tres días ya se ha cumplido con un cargo del banco
- **THEN** la previsión de saldo no vuelve a restar ese importe

### Requirement: Avisos de ocurrencias en cuentas vinculadas
En las cuentas vinculadas con conexión sana, el sistema SHALL sustituir el aviso de movimiento creado por el programado por un aviso «recibo recibido» al cumplirse la ocurrencia y por un aviso «recibo vencido» al vencer. Los avisos SHALL usar los mismos canales (email y push) que el aviso de ejecución actual.

#### Scenario: Recibo recibido
- **WHEN** una ocurrencia esperada se cumple con un movimiento del banco
- **THEN** el usuario recibe el aviso «recibo recibido» con el programado, el importe real y la fecha

#### Scenario: Sin aviso de creación al quedar esperada
- **WHEN** una ocurrencia pasa a estar esperada al ejecutarse el programado
- **THEN** no se envía el aviso de movimiento creado

### Requirement: Emparejado de movimientos ya registrados
El sistema SHALL seguir emparejando un movimiento pendiente del banco con un gasto, ingreso o traspaso ya registrado en Kash de la misma cuenta y tipo, con el importe exacto y una diferencia de fecha de 3 días como máximo. Así no se crea uno nuevo. Esto cubre los movimientos creados por un programado cuando la conexión no estaba sana y los registrados antes de este cambio.

#### Scenario: Programado creado con la conexión caducada
- **WHEN** un programado creó un gasto con la conexión caducada y, tras renovarla, el banco importa ese cargo con el mismo importe dos días después
- **THEN** el cargo queda emparejado con el gasto existente y no se crea otro

### Requirement: [FRONT] Opción de importe variable en los formularios
Los formularios de gasto, ingreso y traspaso programado SHALL mostrar la opción «importe variable» y, cuando está activa, un campo con el margen en porcentaje.

#### Scenario: Activar importe variable
- **WHEN** el usuario activa «importe variable» en el formulario de un programado
- **THEN** aparece el campo de margen con un valor por defecto, que puede editar

### Requirement: [FRONT] Sugerencias de programado y encajes automáticos en la bandeja
La bandeja del banco SHALL mostrar en cada movimiento con encaje dudoso las ocurrencias candidatas, con las acciones de confirmar y rechazar. También SHALL listar los encajes automáticos recientes, con la opción de deshacerlos.

#### Scenario: Movimiento con sugerencia
- **WHEN** el usuario abre la bandeja y hay un cargo con encaje dudoso
- **THEN** el cargo muestra «¿Es <programado>?» con las acciones de confirmar y rechazar

#### Scenario: Encaje automático reciente
- **WHEN** el usuario abre la bandeja después de que un programado se haya cumplido automáticamente
- **THEN** lo ve en los movimientos automáticos recientes, con la opción de deshacerlo
