# Kash-Workspace

Workspace de OpenSpec de **Kash** (gestión económica personal/profesional): specs, diseño técnico, tareas y seguimiento — **no contiene código de aplicación**. El código vive en dos repos independientes, clonados dentro de esta carpeta:

- [Kash-Backend](https://github.com/SergioIzq/Kash-Backend) — API en .NET 10 (DDD + Hexagonal + CQRS)
- [Kash-Frontend](https://github.com/SergioIzq/Kash-Frontend) — SPA/PWA en Angular

> - **Repos, ramas, build y alcance:** [`workspace.yaml`](workspace.yaml).
> - **Contexto de negocio para la IA:** `context` de [`openspec/config.yaml`](openspec/config.yaml).
> - **Reglas para agentes:** [`AGENTS.md`](AGENTS.md).

Un change es **uno solo** aunque toque los dos repos: un único `proposal`, `design` y `tasks`. Las specs son por capacidad de negocio, no por repo; lo exclusivo de un repo se marca `[BACK]` o `[FRONT]`.

## Clonar el proyecto completo

```bash
git clone https://github.com/SergioIzq/Kash-Workspace.git
cd Kash-Workspace
git clone https://github.com/SergioIzq/Kash-Backend.git
git clone https://github.com/SergioIzq/Kash-Frontend.git
```

Quedan como tres repos independientes dentro de `Kash-Workspace/` (`.gitignore` excluye los dos de código). Si falta alguno, `/comando:explore` lo clona solo desde la `url` de `workspace.yaml`.

Después, una vez por máquina, genera los comandos `opsx` y las skills de OpenSpec (respeta el `config.yaml` existente):

```bash
openspec init --tools claude .
```

Abre Claude Code en esta carpeta. Como los dos repos de código están dentro, no hace falta `--add-dir`.

## Cómo se trabaja un change

```
explore ──► propose ──► (PR de specs) ──► apply ──► pull-request (por repo) ──► merge ──► archive
               ▲                            │
               └────────── update ◄─────────┘
```

| Comando | Qué hace |
|---|---|
| `/comando:explore [tema]` | Valida los repos de `workspace.yaml` y explora. No escribe código. |
| `/comando:propose <idea \| #issue>` | Crea o vincula el issue y genera `proposal`, `design`, `tasks` (por repo) y las delta specs. |
| `/comando:update [change]` | Reconcilia los artefactos cuando el plan cambia. |
| `/comando:apply [change]` | Marca el issue en curso, crea la rama del change en cada repo afectado, compila e implementa. |
| `/comando:pull-request [id] [rama]` | Commit, push y PR de un repo. |
| `/comando:sync [change]` | Fusiona las delta specs en `specs/` sin archivar. |
| `/comando:archive [change]` | Archiva con las PRs de código fusionadas, cierra el issue y reconcilia los repos. |
| `/comando:graph` | Regenera el grafo de código unificado de los dos repos. |

Las reglas completas (gitflow, fusión de PRs, paso a producción, reconciliación) están en [`AGENTS.md`](AGENTS.md); la guía de uso, en [`docs/guia-openspec-montrel.md`](docs/guia-openspec-montrel.md).

## Seguimiento con GitHub Issues y Project

**1 change = 1 issue** en este repo, reflejado en el Project «Kash» (columnas Idea → Propuesta → En curso → En develop → Hecho). El change recuerda su issue en la primera línea de su `proposal.md`: `Seguimiento: SergioIzq/Kash-Workspace#12`. Las etiquetas `idea`, `propuesta` y `en-curso` y los Issue Types (Feature, Bug, Task) deben existir; los commands no los crean.

## Requisitos

OpenSpec ≥ 1.9, GitHub CLI (`gh auth login`), .NET 10 SDK, Node y npm, y opcionalmente Python ≥ 3.10 con graphify para el grafo.
