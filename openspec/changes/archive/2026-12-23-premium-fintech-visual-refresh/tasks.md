## 1. Frontend (front)

### Estados vacíos

- [x] 1.1 Crear `shared/components/empty-state.component.ts` con ilustración SVG que usa variables del tema, icono, título, descripción, acciones proyectadas y variante compacta
- [x] 1.2 Sustituir los bloques `.kash-empty` de Gastos, Ingresos, Traspasos, Gastos/Ingresos/Traspasos programados, Nuevos del banco y retorno de conexión bancaria
- [x] 1.3 Sustituir los bloques `text-center py-8` de Cuentas, Reglas de categorización e Inversiones (tabla y tarjetas)
- [x] 1.4 Añadir estado vacío con acción a Objetivos, Gastos compartidos, Etiquetas, Presupuestos y Resumen del mes
- [x] 1.5 Dar el mismo medallón por CSS a los listados de `ngx-crud-ui` (categorías, conceptos, clientes, proveedores, personas, formas de pago)

### Skeletons

- [x] 1.6 Crear `shared/components/panel-skeleton.component.ts` con variantes barras, filas, tabla y gráfico
- [x] 1.7 Sustituir los "Cargando…"/"Calculando…" de bancos conectados, configuración de banca, conciliación, previsión de saldo y Nuevos del banco
- [x] 1.8 Usar skeletons en los paneles del dashboard (presupuestos, próximos, objetivos, gasto por categoría) y en el KPI de margen

### Atajos de teclado

- [x] 1.9 Crear `AtajosService` con la tabla de navegación y los grupos de la ayuda
- [x] 1.10 Crear `app-atajos` (montado en el layout): `?`, `N`, `I`, `O` y secuencias `G` + tecla, con las exclusiones de campos, modificadores y diálogos abiertos
- [x] 1.11 Interpretar `?nuevo=1` en Gastos e Ingresos para abrir el alta
- [x] 1.12 Enlazar la ayuda de atajos desde el Centro de Ayuda
- [x] 1.18 Impedir que la `N` de Gastos, Ingresos y Traspasos abra el alta con un diálogo o panel abierto (ayuda, confirmaciones), con la misma comprobación que los atajos globales

### Dashboard personalizable

- [x] 1.13 Crear `DashboardPreferenciasService` (localStorage, fusión con widgets actuales, restablecer) y sus tests
- [x] 1.14 Crear el diálogo `app-personalizar-dashboard` con interruptores, arrastrar y soltar y flechas
- [x] 1.15 Reestructurar `dashboard.page.ts` por widgets con `@switch` y rejilla densa de 3 columnas

### Verificación

- [x] 1.16 `ng build` sin errores y tests unitarios en verde
- [x] 1.17 Revisión manual en el navegador con datos reales (escritorio, móvil, modo oscuro): estados vacíos, skeletons, atajos y personalización del dashboard
