## ADDED Requirements

### Requirement: Buscador con el teclado
El sistema SHALL abrir el buscador global con `/` y con `Ctrl+K` (`Cmd+K` en Mac), y SHALL ignorar los dos atajos mientras haya un diálogo o panel abierto, para no tapar ni perder lo que el usuario tiene a medias.

#### Scenario: Abrir con la barra
- **WHEN** el usuario pulsa `/` fuera de un campo de texto y sin ningún diálogo abierto
- **THEN** se abre el buscador

#### Scenario: Barra dentro de un campo
- **WHEN** el foco está en un campo de texto y el usuario pulsa `/`
- **THEN** el carácter se escribe en el campo y el buscador no se abre

#### Scenario: Ctrl+K desde un campo de la página
- **WHEN** el foco está en un campo de la página, sin ningún diálogo abierto, y el usuario pulsa `Ctrl+K`
- **THEN** se abre el buscador

#### Scenario: Con un diálogo o panel delante
- **WHEN** hay un diálogo o panel abierto (por ejemplo, el formulario de un gasto o la ayuda de atajos) y el usuario pulsa `/` fuera de un campo o `Ctrl+K`
- **THEN** el buscador no se abre y el diálogo sigue como estaba

#### Scenario: Ctrl+K no pasa al navegador
- **WHEN** el usuario pulsa `Ctrl+K` con un diálogo abierto
- **THEN** tampoco se ejecuta la acción propia del navegador para esa combinación
