## Purpose

Define cuándo se puede eliminar una cuenta, qué responde el sistema cuando no se puede y qué ocurre con los datos relacionados, para que ningún movimiento activo se pierda al hacerlo.

## ADDED Requirements

### Requirement: [BACK] Eliminar una cuenta propia que no está en uso
El sistema SHALL eliminar la cuenta cuando pertenece al usuario autenticado y no está en uso, sea cual sea su saldo.

#### Scenario: Cuenta sin movimientos
- **WHEN** el usuario elimina una cuenta suya con saldo 100 y sin movimientos, programados ni vínculo con el banco
- **THEN** el sistema responde con éxito y la cuenta deja de existir

#### Scenario: Cuenta ligada a un objetivo de ahorro
- **WHEN** el usuario elimina una cuenta que no está en uso y a la que está ligado un objetivo de ahorro
- **THEN** la cuenta se elimina y el objetivo se conserva, sin cuenta ligada

### Requirement: [BACK] Cuenta inexistente o de otro usuario
El sistema SHALL responder 404 cuando la cuenta no existe o pertenece a otro usuario, con la misma respuesta en ambos casos y sin modificar ningún dato.

#### Scenario: Cuenta de otro usuario
- **WHEN** el usuario intenta eliminar una cuenta de otro usuario
- **THEN** el sistema responde 404 y la cuenta se conserva

#### Scenario: Cuenta inexistente
- **WHEN** el usuario intenta eliminar una cuenta con un identificador que no existe
- **THEN** el sistema responde 404

### Requirement: [BACK] Una cuenta en uso no se elimina
El sistema SHALL responder 409, con un mensaje que indique el motivo, cuando la cuenta tiene gastos, ingresos o traspasos no eliminados, la usa un gasto, ingreso o traspaso programado, activo o no, o está vinculada a una cuenta del banco. En los traspasos cuenta tanto el origen como el destino. El sistema MUST conservar la cuenta y todos sus datos, incluida su papelera.

#### Scenario: Cuenta con movimientos
- **WHEN** el usuario elimina una cuenta que tiene un gasto, un ingreso o un traspaso no eliminado
- **THEN** el sistema responde 409, indica que la cuenta tiene movimientos y conserva la cuenta y los movimientos

#### Scenario: Cuenta de destino de un traspaso
- **WHEN** el usuario elimina una cuenta cuyo único movimiento es un traspaso recibido
- **THEN** el sistema responde 409 y conserva la cuenta y el traspaso

#### Scenario: Cuenta usada por un programado
- **WHEN** el usuario elimina una cuenta sin movimientos que usa un programado inactivo
- **THEN** el sistema responde 409, indica que la cuenta tiene movimientos programados y conserva ambos

#### Scenario: Cuenta vinculada al banco
- **WHEN** el usuario elimina una cuenta sin movimientos ni programados que está vinculada a una cuenta del banco
- **THEN** el sistema responde 409 e indica que antes hay que desvincularla

### Requirement: [BACK] La papelera se elimina con la cuenta
Los movimientos de la papelera SHALL NOT impedir el borrado de la cuenta. Al eliminarla, el sistema SHALL eliminar definitivamente los movimientos de la papelera que la usan, con sus datos adicionales y sus tickets, y SHALL conservar los de otras cuentas.

#### Scenario: Cuenta con movimientos solo en la papelera
- **WHEN** el usuario elimina una cuenta cuyos únicos movimientos están en la papelera
- **THEN** la cuenta y esos movimientos se eliminan definitivamente, con sus etiquetas y tickets

#### Scenario: Restaurar después de eliminar la cuenta
- **WHEN** el usuario intenta deshacer la eliminación de un movimiento cuya cuenta ya se ha eliminado
- **THEN** el sistema responde 404 y no crea ningún movimiento

#### Scenario: Papelera de otras cuentas
- **WHEN** se elimina una cuenta y hay movimientos en la papelera que solo usan otras cuentas
- **THEN** esos movimientos siguen en la papelera y se pueden restaurar
