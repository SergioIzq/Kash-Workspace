# confirmacion-movimientos-banco Specification

## Purpose
Avisa de los gastos e ingresos apuntados a mano que el banco no confirma y permite resolver cada aviso, enlazándolo con su movimiento del banco o dándolo por verificado.

## Requirements

### Requirement: Aviso de movimientos sin confirmar por el banco
El sistema SHALL avisar de los gastos e ingresos de una cuenta vinculada al banco cuya fecha tenga entre 5 y 60 días, no sea anterior al primer movimiento leído de esa cuenta y que no estén enlazados con ningún movimiento del banco ni verificados por el usuario.

#### Scenario: Apuntado que el banco no trae
- **WHEN** un gasto de una cuenta vinculada tiene 10 días y ningún movimiento del banco enlazado
- **THEN** aparece en el aviso

#### Scenario: Apuntado reciente
- **WHEN** un gasto de una cuenta vinculada tiene 2 días y ningún movimiento del banco enlazado
- **THEN** no aparece en el aviso

### Requirement: Buscar candidatos en el banco
Para un movimiento del aviso, el sistema SHALL ofrecer los movimientos ya leídos del banco de su misma cuenta y tipo cuya fecha difiera 15 días como máximo y cuyo importe difiera un 20 % como máximo del importe apuntado. SHALL incluir los pendientes, los descartados, los aceptados y los emparejados, y SHALL excluir los que el banco aún no ha contabilizado y los enlazados con un traspaso existente. SHALL ordenarlos con los de importe exacto primero y, dentro de cada grupo, por cercanía de fecha, y SHALL ofrecer 10 como máximo. Cada candidato SHALL indicar si ya está enlazado con otro gasto o ingreso existente, y con cuál.

#### Scenario: Cargo descartado
- **WHEN** el usuario busca un gasto de 17,99 € y en la misma cuenta hay un cargo descartado de 17,99 € con 4 días de diferencia
- **THEN** ese cargo aparece como candidato sin duplicado

#### Scenario: Cargo ya aceptado
- **WHEN** el cargo del banco de 17,99 € ya se aceptó y creó otro gasto que sigue existiendo
- **THEN** aparece como candidato con los datos de ese otro gasto

#### Scenario: Cargo aceptado cuyo gasto se eliminó
- **WHEN** el cargo del banco se aceptó pero el gasto que creó ya se eliminó
- **THEN** aparece como candidato sin duplicado

#### Scenario: Importe parecido
- **WHEN** hay un cargo de 18,50 € y otro de 17,99 € en el margen de fechas de un gasto de 17,99 €
- **THEN** aparecen los dos, primero el de 17,99 €

#### Scenario: Sin candidatos
- **WHEN** ningún movimiento leído de la cuenta cumple las condiciones
- **THEN** el sistema devuelve una lista vacía

### Requirement: Enlazar con un movimiento del banco
Al enlazar un movimiento del aviso con un candidato sin duplicado, el sistema SHALL dejarlo confirmado por el banco, quitarlo del aviso y sacar el movimiento del banco de la bandeja si estaba pendiente. El importe, la fecha y la clasificación del movimiento de Kash y el saldo de la cuenta SHALL quedar como estaban.

#### Scenario: Enlazar un cargo descartado
- **WHEN** el usuario enlaza su gasto con un cargo descartado
- **THEN** el gasto queda confirmado por el banco, desaparece del aviso y el saldo no cambia

#### Scenario: Enlazar un cargo pendiente
- **WHEN** el usuario enlaza su gasto con un cargo pendiente en la bandeja
- **THEN** el cargo sale de la bandeja y no se crea ningún gasto nuevo

#### Scenario: Movimiento de otro usuario
- **WHEN** el movimiento de Kash o el del banco no existe o es de otro usuario
- **THEN** la API responde 404 y no cambia nada

#### Scenario: Movimiento del banco que no es candidato
- **WHEN** se pide enlazar con un movimiento del banco de otra cuenta o de otro tipo
- **THEN** la API rechaza la petición y no cambia nada

### Requirement: Resolver un duplicado al enlazar
Si el movimiento del banco elegido ya está enlazado con otro gasto o ingreso existente, el sistema SHALL exigir que el usuario elija cuál conservar. El conservado SHALL quedar confirmado por el banco y el otro SHALL ir a la papelera. Si el eliminado se creó al aceptar un movimiento del banco que el saldo de la cuenta ya incluía, el saldo SHALL quedar igual; en los demás casos, SHALL revertirse su efecto como en cualquier borrado.

#### Scenario: Conservar el apuntado a mano
- **WHEN** el usuario elige conservar el gasto que apuntó a mano
- **THEN** el gasto que creó el banco va a la papelera y el apuntado a mano queda confirmado por el banco

#### Scenario: Conservar el que creó el banco
- **WHEN** el usuario elige conservar el gasto que creó el banco
- **THEN** el apuntado a mano va a la papelera, desaparece del aviso y el otro sigue confirmado por el banco

#### Scenario: Enlazar sin elegir
- **WHEN** se pide enlazar con un movimiento que tiene duplicado sin indicar cuál conservar
- **THEN** la API responde 409 y no cambia nada

#### Scenario: Duplicado que cumplía un programado
- **WHEN** se elimina un gasto que cumplía una ocurrencia de un programado y se conserva el apuntado a mano
- **THEN** la ocurrencia sigue cumplida, ahora con el gasto conservado

### Requirement: Verificar a mano
El usuario SHALL poder marcar un movimiento del aviso como verificado. El sistema SHALL guardar la verificación en el servidor y dejar de avisar de ese movimiento en todos los dispositivos. Un movimiento verificado a mano SHALL NOT mostrarse como confirmado por el banco, y SHALL poder emparejarse después si el banco lo envía. El usuario SHALL poder deshacer la verificación.

#### Scenario: Verificar
- **WHEN** el usuario marca un gasto del aviso como verificado y abre Kash en otro dispositivo
- **THEN** el gasto no aparece en el aviso en ninguno de los dos

#### Scenario: Verificar dos veces
- **WHEN** se marca como verificado un movimiento que ya lo estaba
- **THEN** la API responde correctamente y no cambia nada

#### Scenario: Deshacer la verificación
- **WHEN** el usuario deshace la verificación de un gasto que sigue sin enlazar
- **THEN** el gasto vuelve al aviso

#### Scenario: El banco lo envía después
- **WHEN** llega del banco un cargo que encaja con un gasto verificado a mano, según las reglas del emparejado automático
- **THEN** se empareja con ese gasto y queda confirmado por el banco

### Requirement: [FRONT] Acciones del aviso
Cada movimiento del aviso SHALL mostrar las acciones «Buscar en el banco» y «Ya está verificado». La búsqueda SHALL mostrar la fecha, la descripción y el importe de cada candidato, destacar los importes distintos del apuntado y, si hay duplicado, mostrar los dos movimientos y pedir cuál conservar, indicando que el otro irá a la papelera. Tras resolverlo, el aviso y su contador en el dashboard SHALL actualizarse.

#### Scenario: Verificar desde el aviso
- **WHEN** el usuario pulsa «Ya está verificado»
- **THEN** el movimiento desaparece del aviso y se ofrece «Deshacer»

#### Scenario: Búsqueda sin resultados
- **WHEN** el usuario pulsa «Buscar en el banco» y no hay candidatos
- **THEN** se indica que no hay movimientos parecidos y se ofrece «Ya está verificado»

#### Scenario: Último movimiento resuelto
- **WHEN** el usuario resuelve el único movimiento del aviso
- **THEN** el aviso desaparece de «Nuevos del banco» y del dashboard
