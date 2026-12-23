## 1. Backend (back)

- [x] 1.1 Añadir a `.github/workflows/ci-cd.yml` el job que crea el tag tras publicar la imagen, solo en push a `main`
- [x] 1.2 Probar el script en un repo temporal: con `v3.0.1-Fix-caché` da `v3.0.2`; sin tags, `v1.0.0`; con `v3.0.9` y `v3.0.10`, `v3.0.11`; y repetido sobre el mismo commit no crea otro

## 2. Frontend (front)

- [x] 2.1 Hacer que `/` y `Ctrl+K` no abran el buscador con un diálogo o panel abierto, usando `hayDialogoAbierto()`
- [x] 2.2 Añadir tests de los escenarios de «Buscador con el teclado»
- [x] 2.3 Añadir a `.github/workflows/ci-cd.yml` el mismo job de tag, y probarlo con `v3.0.1-Fix-formato-Es`
- [x] 2.4 Pasar los tests unitarios y `npm run build`
- [x] 2.5 Comprobar en el navegador `/` y `Ctrl+K` con la ayuda de atajos y con el formulario de un gasto abiertos, y sin nada delante
