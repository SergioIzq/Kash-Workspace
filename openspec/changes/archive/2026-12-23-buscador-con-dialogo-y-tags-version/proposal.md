Seguimiento: SergioIzq/Kash-Workspace#17

## Why

`/` y `Ctrl+K` abren el buscador aunque haya un diálogo o panel delante, en contra de la spec `atajos-teclado`. Con el formulario de un gasto a medias, elegir un resultado navega a otra pantalla. Aparte, el paso a producción del back y el front no crea el tag `vX.Y.Z` que describe `AGENTS.md`, así que no queda registrado qué versión se publicó en cada momento.

## What Changes

- `/` y `Ctrl+K` (`Cmd+K` en Mac) no abren el buscador si hay un diálogo o panel abierto. Sin diálogo, todo sigue igual: `Ctrl+K` también funciona con el foco en un campo de la página.
- El CI del back y el del front crean el tag `vX.Y.Z` en cada paso a `main`, después de publicar la imagen. La numeración sigue desde el último tag existente (`v3.0.1-…` en los dos), así que el primero será `v3.0.2`.

## Scope

- Repos afectados: `back` y `front`.
- `front`: el atajo del buscador global y el CI.
- `back`: solo el CI.

## Non-goals

- Etiquetar las imágenes de Docker con la versión: ya llevan `sha-<commit>`.
- Crear tags para despliegues anteriores o renombrar los existentes.
- Mostrar la versión en la app.
- Cambiar el botón de buscar de la barra superior.

## Capabilities

### New Capabilities

(ninguna)

### Modified Capabilities

- `atajos-teclado`: se añade el comportamiento del buscador con `/` y `Ctrl+K`, que no tenía escenarios propios. Los tags son proceso de publicación, no comportamiento de la app, y no llevan spec.

## Impact

- `front`: `src/app/layout/component/app.busqueda-global.ts` y `.github/workflows/ci-cd.yml`.
- `back`: `.github/workflows/ci-cd.yml`.
- Sin cambios de API, de base de datos ni de dependencias.
