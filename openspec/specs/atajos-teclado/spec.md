# atajos-teclado Specification

## Purpose

Permite crear movimientos, buscar, ocultar importes y navegar con el teclado desde cualquier pantalla, sin interferir con la escritura ni con los diálogos abiertos, y descubrir los atajos en una ayuda.

## Requirements

### Requirement: Atajos de teclado globales
El sistema SHALL ofrecer atajos de teclado en cualquier pantalla de la sesión iniciada para crear movimientos, buscar, ocultar importes y navegar, sin interferir con la escritura en formularios ni con diálogos abiertos.

#### Scenario: Nuevo gasto desde cualquier pantalla
- **WHEN** el usuario pulsa `N` en una pantalla distinta de Gastos, Ingresos o Traspasos
- **THEN** el sistema abre la pantalla de Gastos con el formulario de alta abierto

#### Scenario: N en pantallas con alta propia
- **WHEN** el usuario pulsa `N` en Ingresos o Traspasos
- **THEN** se abre el alta de esa pantalla (ingreso o traspaso), como hasta ahora

#### Scenario: Nuevo ingreso
- **WHEN** el usuario pulsa `I`
- **THEN** el sistema abre la pantalla de Ingresos con el formulario de alta abierto

#### Scenario: Navegar con G y una tecla
- **WHEN** el usuario pulsa `G` y, en poco más de un segundo, una de las teclas de destino (por ejemplo `D`)
- **THEN** el sistema navega a la pantalla correspondiente (por ejemplo el dashboard) y, mientras espera la segunda tecla, muestra un indicador con las opciones

#### Scenario: Ocultar importes
- **WHEN** el usuario pulsa `O`
- **THEN** se alterna la visibilidad de los importes, igual que con el botón del ojo de la barra superior

#### Scenario: Escribiendo en un campo
- **WHEN** el foco está en un campo de texto, selector o área editable y el usuario pulsa una tecla de atajo
- **THEN** la tecla se escribe con normalidad y no se ejecuta ningún atajo

#### Scenario: Con un diálogo o panel abierto
- **WHEN** hay un diálogo o panel lateral abierto (por ejemplo el formulario de un gasto)
- **THEN** los atajos globales no se ejecutan

### Requirement: Ayuda de atajos
El sistema SHALL mostrar la lista completa de atajos al pulsar `?` y desde el Centro de Ayuda.

#### Scenario: Abrir la ayuda con ?
- **WHEN** el usuario pulsa `?` fuera de un campo de texto
- **THEN** se abre un diálogo con los atajos agrupados (General, Crear, Ir a…) y sus teclas

#### Scenario: Abrir la ayuda desde el Centro de Ayuda
- **WHEN** el usuario pulsa "Ver atajos" en el Centro de Ayuda
- **THEN** se abre el mismo diálogo de atajos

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
