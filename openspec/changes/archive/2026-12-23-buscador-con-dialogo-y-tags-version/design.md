## Context

- El buscador escucha `keydown` por su cuenta (`AppBusquedaGlobal.atajo()`), fuera del componente de atajos globales. Por eso no comparte su comprobación de diálogos, `hayDialogoAbierto()` (`layout/service/atajos.service.ts`), que desde Kash-Frontend#76 usan también Gastos, Ingresos y Traspasos.
- El repo de specs ya crea tags con `.github/workflows/release-tag.yml`, que solo reconoce tags `vX.Y.Z` exactos. Los del back y el front llevan sufijo (`v3.0.1-Fix-caché`, `v3.0.1-Fix-formato-Es`): copiado tal cual, no encontraría ninguno y crearía `v1.0.0`.

## Goals / Non-Goals

**Goals:**
- Una sola regla de «hay un diálogo delante» para todos los atajos.
- Un tag por cada imagen publicada desde `main`, con numeración continua.

**Non-Goals:**
- Unificar los dos escuchadores de teclado.
- Compartir el script de tags entre repos con una action propia.

## Decisions

**1. Reutilizar `hayDialogoAbierto()` en el buscador.**
Se aplica a los dos atajos. Dejar `Ctrl+K` activo con un diálogo se descarta: funciona también al escribir en un formulario, y elegir un resultado navega y pierde lo escrito.

**2. `Ctrl+K` cancela siempre la acción del navegador; `/`, solo cuando abre el buscador.**
Si `Ctrl+K` se ignorase sin más, el navegador llevaría el foco a su barra de búsqueda. Con el propio buscador abierto, `Ctrl+K` no hace nada, igual que ahora.

**3. El tag, en un job final de `ci-cd.yml`.**
Depende del job que publica la imagen y solo corre con un push a `main`, así que un build o una publicación fallidos no dejan tag. Un workflow aparte, como el del repo de specs, no sabría si la imagen se publicó. El job es el único con `contents: write`.

**4. Leer la versión del principio del tag.**
Se extrae `vX.Y.Z` de cada tag, con o sin sufijo, se toma la mayor y se sube el patch. El resto sigue el script de specs: si el commit ya tiene versión no crea otra, y si el tag ya existe en el remoto recalcula. Minor y major se suben creando el tag a mano.

## Risks / Trade-offs

- [El tag dispara otra vez el CI, que escucha `v*.*.*`] → Los tags subidos con `GITHUB_TOKEN` no lanzan workflows. No usar un token personal en ese job.
- [Un tag mal puesto altera la numeración] → Los tags no están protegidos: se borra y el siguiente se recalcula.
- [Script duplicado en dos repos] → Aceptado: son pocas líneas y cambian poco.

## Migration Plan

1. PRs a `develop` en back y front; el orden da igual, no dependen entre sí.
2. Al pasar cada uno a `main`, comprobar que el CI termina en verde y crea `v3.0.2`, y que no se lanza una segunda ejecución por el tag.
3. En el siguiente paso a `main` del repo de specs, comprobar que `release-tag.yml` se ejecuta y crea `v1.0.0`: a 2026-12-23 no consta ninguna ejecución, ni ningún tag.

Vuelta atrás: revertir la PR; los tags creados no afectan a lo desplegado.

## Open Questions

- Por qué no se ha ejecutado `release-tag.yml` en el repo de specs. Actions está habilitado y el workflow, activo y en `main`. No bloquea este change.
