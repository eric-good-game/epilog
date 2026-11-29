# AI Development OS — Kit base

Kit independiente del stack para aplicar el modelo de trabajo AI-First a un repositorio.
Copia el contenido en la raíz del proyecto sin mover `src`, `app` ni `packages`.

## Qué incluye

| Ruta | Contenido |
| --- | --- |
| `AGENTS.md` | Instrucciones comunes para cualquier agente (fuente única) |
| `CLAUDE.md` | Importa `AGENTS.md` y añade lo específico de Claude Code |
| `.claude/settings.json` | Permisos base con los bloqueos de secretos (fase 0) y el hook de ownership |
| `.claude/hooks/role-guard.sh` | Hook que separa los archivos de Producto e Implementación (requiere `jq`) |
| `.claude/agents/` | 6 subagents: code-explorer, software-architect, implementer, qa-engineer, code-reviewer (Implementación) y plan-reviewer (Producto) |
| `.claude/skills/` | Implementación: bootstrap-context, plan-feature, implement-task, review-code, commit, close-session, prepare-release. Producto: discovery, spec, adr, learning, review-plan, review-progress |
| `.claude/product/role.md` | Reglas del rol de Producto, añadidas al system prompt de su sesión |
| `scripts/product-session.sh` | Abre la sesión de Producto en su propio worktree |
| `docs/engineering/ai-policy.md` | Qué se bloquea, qué requiere aprobación y qué va a cada proveedor |
| `docs/engineering/conventions.md` | Convenciones y anatomía de un slice (por completar según el stack) |
| `docs/architecture/decisions/ADR-0001-vertical-slice.md` | Primer ADR, en estado Propuesto |
| `docs/templates/` | Todas las plantillas del sistema |
| `docs/work/` | Carpetas de tareas y handoffs, vacías |

## Orden de instalación

1. **Fase 0 (antes de abrir Claude Code en el repo):**
   - Copia `.claude/settings.json` y `.claude/hooks/` (el hook que referencia) y revisa `.gitignore` (secretos y `.env`).
   - Si hay remote: protege la rama principal (PR obligatorio y CI en verde). Sin remote, el proyecto trabaja en modo local (ver "Ramas e integración").
2. Copia el resto del kit.
3. Arranque, según el caso:
   - **Proyecto nuevo:** `/discovery` en la sesión de Producto (paso 5) → `/bootstrap-context` en la sesión de Implementación → `/spec`.
   - **Proyecto existente:** `/bootstrap-context` → `/discovery` si aún no hay visión → `/spec`.
   Hasta que `/bootstrap-context` crea `project-context.md` y `current-state.md`, las sesiones avisan de que faltan y no los inventan.
4. Completa los huecos marcados con `TODO(stack)` en `AGENTS.md`, `conventions.md` y `settings.json`.
   Revisa ADR-0001 (Vertical Slice) y márcalo como Aceptado, o ajústalo: solo tú aceptas un ADR.
5. Haz commit del kit y abre la sesión de Producto con `scripts/product-session.sh` (ver "Dos sesiones").
6. Haz la tarea de prueba antes del primer slice real.

## Dos sesiones: Producto e Implementación

Producto (Discovery, specs, ADRs, revisiones) e Implementación trabajan en el mismo repositorio pero en sesiones separadas:

| | Implementación | Producto |
| --- | --- | --- |
| Carpeta | Checkout principal | Worktree `../<repo>-product` (HEAD detached en la rama principal) |
| Cómo se abre | `claude --name <repo>-implementation` | `scripts/product-session.sh` (sesión `<repo>-product`) |
| Reglas | `AGENTS.md` + `CLAUDE.md` | Lo anterior + `.claude/product/role.md` |
| Skills | `/plan-feature`, `/implement-task`, … | `/discovery`, `/spec`, `/adr`, … |

- Las dos sesiones comparten las ramas locales: Producto lee `feature/<x>` con `git show` en cuanto Implementación hace commit, sin push.
- Git no permite abrir una rama que ya está abierta en otro worktree; eso evita que las dos sesiones escriban a la vez en el mismo slice.
- `role-guard.sh` bloquea que la sesión de Producto edite o haga commit de archivos de Implementación, y pide confirmación cuando Implementación toca archivos de Producto. Los skills de Producto se detienen fuera de su sesión (`AI_ROLE=product`).
- El worktree de Producto solo ve el kit y los documentos que ya están en commit.
- **Avisos entre roles:** un archivo versionado por slice y rol (`docs/product/notices/<slice>.md` y `docs/work/notices/<slice>.md`, plantilla `docs/templates/notices.md`). Un mensaje directo entre sesiones solo sirve para señalar un aviso; nunca sustituye tu aprobación. Una sola sesión de Implementación activa por checkout.
- **Memoria automática desactivada** (`autoMemoryEnabled: false`): Claude Code la comparte entre los worktrees del mismo repo, así que cruzaría de un rol a otro. Los pendientes van a avisos y handoffs, y las reglas a los documentos del proyecto.

## Ramas e integración

| Rama | Sale de | Para qué | Se integra en |
| --- | --- | --- | --- |
| `feature/<slice>` | principal | Spec, plan, tareas, código y estado del slice | principal |
| `task/<slice>-<nn>-<slug>` | `feature/<slice>` | Una tarea | `feature/<slice>` (`--no-ff`, con `/commit`) |
| `docs/<tema>` | principal | Discovery, roadmap, learning, estado tras un merge | principal |
| `chore/<tema>` | principal | Configuración, tooling, bootstrap | principal |
| `release/<versión>` | principal | CHANGELOG y versión de una release; tag `v<versión>` | principal |

- **Con remote:** la rama principal solo cambia por PR.
- **Modo local (sin remote):** la sesión de Implementación integra con `git merge --ff-only <rama>`, después de que el humano apruebe ese merge. Nunca se hace commit directamente en la rama principal.
- Cada sesión suelta la rama al terminar su commit (`git switch --detach`) para que la otra pueda usarla.
- Un slice está **ocupado** si su rama está abierta en otro worktree o tiene una rama `task/<slice>-*` sin merge. Producto no escribe en un slice ocupado: deja el cambio como aviso.
- **Cierre de un slice:** tags `<slice>-spec` y `<slice>-done`, borrado de las ramas con `git branch -d` y una rama `docs/<slice>-done` compartida para el roadmap y el estado tras el merge.

## Deshacer trabajo de un agente

- **No rebobines con restauración de código.** Los checkpoints de Claude Code solo registran lo editado con Edit/Write, no los cambios hechos con scripts de Bash, y no saben de `git switch`. En el piloto, un rebobinado borró archivos que estaban en `HEAD` y otro dejó documentación sin los tests que describía.
- Para deshacer: pide a la sesión que revierta el cambio, o usa `git restore` o `git stash` sabiendo qué archivos tocas. Rebobina solo la conversación.

## Valores iniciales para ajustar

- `maxTurns: 60` del implementer: valor de partida, ajústalo con las métricas.
- Modelos y effort por agente: IDs completos, para que el modelo no cambie a mitad de un piloto y las métricas sean comparables. Al salir un modelo nuevo, cámbialos a propósito y anótalo en `metrics.md`.

  | Agente | Modelo | Effort |
  | --- | --- | --- |
  | code-explorer | `claude-sonnet-5-5` | medium |
  | implementer | `claude-sonnet-5-5` (`claude-opus-5-5` con Riesgo Alto) | high |
  | qa-engineer | `claude-sonnet-5-5` | high |
  | code-reviewer | `claude-opus-5-5` | high |
  | plan-reviewer | `claude-opus-5-5` | high |
  | software-architect | `claude-opus-5-5` | high |

- Effort entre `low` y `high`. `xhigh` o `max` solo con tu aprobación: la sesión principal te lo pide con una justificación y lo anota en el handoff. Ojo: `claude-opus-5-5` usa `medium` si no se indica effort, así que el `high` del agente sí cambia su comportamiento.
- No definas `CLAUDE_CODE_EFFORT_LEVEL`: anula el effort de cada agente.
- **Permisos (`allow`):** el kit trae una lista estándar de comandos que solo leen (`git status`, `log`, `show`, `diff`, `ls-tree`, `branch --list`, `worktree list`…). Añade los de test, typecheck, lint y build de tu stack (por ejemplo `Bash(pnpm test)`), para que `qa-engineer` no pida confirmación. No añadas nada que escriba: commit, merge, instalar y borrar siguen en `ask` o requieren aprobación.
- **Ajustar la lista con el uso:** al final de cada sesión, antes de `/clear`, ejecuta `/fewer-permission-prompts` en la sesión de Implementación. Propone añadir a `allow` los comandos de lectura que pidieron confirmación; revisa la propuesta antes de aceptarla, porque cambia `.claude/settings.json` (archivo versionado). En la sesión de Producto el hook le impedirá escribir ese archivo: pídele solo la lista y añádela desde Implementación.
- Comprueba si tu versión de Claude Code ya carga `AGENTS.md` por sí misma; si es así, quita la línea `@AGENTS.md` de `CLAUDE.md` para no cargarlo dos veces.
- **Modo Delegado (sin validar):** `/implement-task` crea un worktree desde la rama de la tarea, instala dependencias con tu aprobación y se lo pasa al implementer. El piloto de readlist usó solo el modo Directo.

## Idioma

Instrucciones para agentes en inglés; documentación y plantillas en español; código e identificadores en inglés.
