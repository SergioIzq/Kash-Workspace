# propiedad-datos-usuario Specification

## Purpose
Garantiza que cada usuario de Kash solo pueda consultar, cambiar y relacionar sus propios datos, aunque conozca los identificadores de otros usuarios.

## Requirements

### Requirement: [BACK] Acceso por identificador solo a lo propio
El sistema SHALL comprobar que un elemento pertenece al usuario autenticado antes de leerlo, modificarlo o borrarlo por su identificador. Si es de otro usuario, MUST responder 404, igual que si no existiera, y MUST NOT devolver sus datos ni cambiarlo.

#### Scenario: Leer un elemento ajeno
- **WHEN** un usuario consulta por su identificador un elemento de otro usuario
- **THEN** recibe 404, sin ningún dato del elemento

#### Scenario: Leer un elemento ajeno consultado hace poco por su dueño
- **WHEN** el dueño consulta un elemento y después otro usuario pide ese mismo identificador
- **THEN** el otro usuario recibe 404

#### Scenario: Modificar un elemento ajeno
- **WHEN** un usuario modifica por su identificador un elemento de otro usuario
- **THEN** recibe 404 y el elemento conserva sus datos y su dueño

#### Scenario: Borrar un elemento ajeno
- **WHEN** un usuario borra por su identificador un elemento de otro usuario
- **THEN** recibe 404 y el elemento sigue existiendo

#### Scenario: Usar un elemento propio
- **WHEN** un usuario lee, modifica o borra un elemento suyo
- **THEN** la operación funciona como hasta ahora

### Requirement: [BACK] Referencias solo a elementos propios
Al crear o modificar, el sistema SHALL comprobar que cada elemento referenciado por identificador existe y es del usuario autenticado. Si alguno no cumple, MUST responder 404 sin guardar nada ni cambiar ningún saldo, aunque la referencia incluya también un nombre.

#### Scenario: Gasto con una cuenta ajena
- **WHEN** un usuario crea un gasto con el identificador de una cuenta de otro usuario
- **THEN** recibe 404, el gasto no se crea y el saldo de esa cuenta no cambia

#### Scenario: Traspaso desde una cuenta ajena
- **WHEN** un usuario crea un traspaso desde una cuenta de otro usuario a una suya
- **THEN** recibe 404 y no cambia el saldo de ninguna de las dos

#### Scenario: Editar un movimiento propio con una cuenta ajena
- **WHEN** un usuario edita un movimiento suyo y le asigna una cuenta de otro usuario
- **THEN** recibe 404 y el movimiento y los saldos quedan como estaban

#### Scenario: Identificador inexistente con nombre
- **WHEN** un usuario crea un gasto con el identificador de una categoría que no existe y un nombre de categoría
- **THEN** recibe 404 y no se crea ni el gasto ni la categoría

#### Scenario: Solo el nombre
- **WHEN** un usuario crea un gasto indicando un nombre de categoría sin identificador
- **THEN** se usa su categoría con ese nombre o, si no la tiene, se crea

### Requirement: [BACK] El dueño es siempre el usuario autenticado
El sistema SHALL asignar lo que se crea al usuario autenticado. Una petición que indique otro usuario MUST rechazarse sin guardar nada. Modificar un elemento MUST NOT cambiar su dueño.

#### Scenario: Crear a nombre de otro usuario
- **WHEN** un usuario crea una cuenta indicando en la petición el identificador de otro usuario
- **THEN** la petición se rechaza con 404 y la cuenta no se crea

#### Scenario: Petición sin usuario
- **WHEN** un usuario crea una cuenta sin indicar ningún usuario
- **THEN** la cuenta se crea a su nombre

### Requirement: [BACK] Movimientos programados con el dueño del programado
Al ejecutar un movimiento programado, cuando no hay sesión, el sistema SHALL aplicar las mismas comprobaciones con el dueño del programado.

#### Scenario: Ejecución de un programado
- **WHEN** llega la fecha de un gasto programado cuyos datos son todos de su dueño
- **THEN** el gasto se crea a nombre de ese dueño y su cuenta se actualiza
