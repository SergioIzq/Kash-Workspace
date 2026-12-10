# transacciones-habituales Specification

## Purpose

[BACK] Exponer las combinaciones completas de gasto/ingreso (concepto, categoría, cuenta, forma de pago y tercero) que un usuario registra con más frecuencia, para que un cliente pueda ofrecerlas como accesos rápidos de un solo toque.

[FRONT] Mostrar al usuario, como accesos de un solo toque, las combinaciones completas de gasto/ingreso que registra con más frecuencia, para poder repetir una transacción habitual (p. ej. "Pan · 2€ · Efectivo · Panadería") sin tener que volver a seleccionar cada campo manualmente.

## Requirements

### Requirement: [BACK] Consulta de gastos habituales
El sistema SHALL exponer un endpoint que devuelva, para el usuario autenticado, un listado de hasta `limit` combinaciones completas de gasto (concepto, categoría, cuenta, forma de pago, proveedor, persona) ordenadas por número de veces registradas de forma descendente, usando la fecha de uso más reciente como criterio de desempate.

#### Scenario: Usuario con combinaciones repetidas
- **WHEN** un usuario autenticado tiene varios gastos con la misma combinación de concepto/categoría/cuenta/forma de pago/proveedor/persona
- **THEN** el sistema incluye esa combinación en el resultado junto con el número de veces que se ha registrado, ordenada según su frecuencia relativa al resto de combinaciones devueltas

#### Scenario: Usuario sin combinaciones repetidas
- **WHEN** un usuario autenticado no tiene ninguna combinación de gasto que se repita (todas sus combinaciones son distintas entre sí)
- **THEN** el sistema devuelve una lista vacía, sin error

#### Scenario: Límite de resultados
- **WHEN** un usuario autenticado solicita el listado de gastos habituales indicando un `limit`
- **THEN** el sistema devuelve como máximo esa cantidad de combinaciones, priorizando las de mayor frecuencia

### Requirement: [BACK] Consulta de ingresos habituales
El sistema SHALL exponer el endpoint equivalente para ingresos, con el mismo comportamiento que `Requirement: [BACK] Consulta de gastos habituales`, agrupando por concepto, categoría, cuenta, forma de pago, cliente y persona.

#### Scenario: Usuario con combinaciones de ingreso repetidas
- **WHEN** un usuario autenticado tiene varios ingresos con la misma combinación de concepto/categoría/cuenta/forma de pago/cliente/persona
- **THEN** el sistema incluye esa combinación en el resultado junto con el número de veces registrada, con el mismo criterio de orden y desempate que gastos habituales

### Requirement: [BACK] Aislamiento entre usuarios
El sistema SHALL calcular las combinaciones habituales únicamente a partir de las transacciones del usuario autenticado, sin incluir combinaciones de otros usuarios aunque coincidan en concepto, categoría, cuenta o forma de pago.

#### Scenario: Coincidencia de nombres entre usuarios
- **WHEN** dos usuarios distintos tienen conceptos con el mismo nombre y combinaciones similares
- **THEN** las combinaciones habituales devueltas a cada usuario reflejan únicamente su propio histórico

### Requirement: [FRONT] Listado de combinaciones habituales por tipo
El sistema SHALL calcular y mostrar, para gastos e ingresos por separado, un conjunto de las combinaciones completas (concepto, categoría, cuenta, forma de pago y tercero si aplica) más frecuentemente registradas por el usuario, ordenadas por número de usos y, en caso de empate, por fecha de uso más reciente.

#### Scenario: Usuario con histórico suficiente
- **WHEN** el usuario tiene varias transacciones repetidas con la misma combinación de concepto/categoría/cuenta/forma de pago
- **THEN** el sistema muestra esa combinación como un chip de transacción habitual, junto con las siguientes combinaciones más repetidas

#### Scenario: Usuario sin histórico repetido
- **WHEN** el usuario no tiene ninguna combinación de campos que se repita en su histórico
- **THEN** el sistema no muestra chips de transacciones habituales, sin bloquear el resto de la pantalla

### Requirement: [FRONT] Repetir una transacción habitual con un toque
Al seleccionar un chip de transacción habitual, el sistema SHALL abrir el formulario de alta correspondiente (gasto o ingreso) con todos los campos de esa combinación ya rellenados, dejando el importe y la fecha como los únicos valores que el usuario normalmente necesita confirmar o ajustar antes de guardar.

#### Scenario: Repetir un gasto habitual
- **WHEN** el usuario pulsa un chip de gasto habitual (ej. "Pan · Efectivo · Panadería")
- **THEN** el sistema abre el formulario de alta de gasto con concepto, categoría, cuenta, forma de pago y proveedor ya rellenados con los valores de esa combinación, con el importe pre-rellenado al último valor usado pero editable, y la fecha por defecto en el día actual

### Requirement: [FRONT] Visibilidad de las transacciones habituales
El sistema SHALL mostrar los chips de transacciones habituales tanto en las pantallas de listado de Gastos e Ingresos como en la vista de alta rápida, usando en los tres sitios el mismo conjunto de combinaciones calculado para ese tipo de transacción.

#### Scenario: Coherencia entre pantallas
- **WHEN** una combinación de gasto aparece como habitual en la pantalla de listado de Gastos
- **THEN** esa misma combinación aparece también como opción en la vista de alta rápida cuando el tipo seleccionado es "Gasto"
