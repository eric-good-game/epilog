# Contexto del proyecto

- Última actualización: 2026-11-29
- Rama principal: `main` (protegida; se integra por pull request en `origin`, github.com/eric-good-game/epilog).

## Producto
- Nombre: pendiente (el repositorio se llama `epilog`; ver Preguntas abiertas).
- Descripción: sitio personal que reúne en un solo catálogo los episodios de varios podcasts publicados en YouTube y los reproduce con el reproductor integrado oficial de YouTube, con cola aleatoria, orden y filtros propios, estado visto/no visto y posición de reproducción sincronizada entre dispositivos.
- Problema: en YouTube, tratar varios podcasts como una colección propia es poco intuitivo, tedioso o exige YouTube Premium.
- Usuarios: una única persona, el dueño del sitio, en ordenador o tablet y desde varios dispositivos.
- Etapa: Desarrollo (sin código todavía).

Hipótesis, umbrales, alcance del MVP y riesgos: `docs/product/vision.md`.

## Stack
Decidido por el humano el 2026-11-29. Pendiente de registrar en ADRs (ver Preguntas abiertas).

- Lenguaje: TypeScript.
- Gestor de paquetes: pnpm.
- Frontend: React, compilado con Vite y `@cloudflare/vite-plugin`; la SPA se sirve como archivos estáticos del mismo Worker.
- Backend: Hono, en Cloudflare Workers.
- Database: pendiente de ADR.
- ORM: pendiente (depende del ADR de almacenamiento).
- Authentication: pendiente de ADR.
- Testing: Vitest con `@cloudflare/vitest-pool-workers`. E2E sin decidir.
- Lint y formato: ESLint (typescript-eslint, reglas de hooks de React) y Prettier.
- Infrastructure: Cloudflare Workers.
- Deployment: Cloudflare Workers; el procedimiento (manual o CI) está sin decidir.

## Arquitectura
Vertical Slice (ADR-0001, en estado Propuesto): cada funcionalidad se especifica en `docs/product/features/<feature>.md` y se implementa en `src/features/<feature>/`. API (Hono) y SPA (React) viven en un solo Worker. `docs/architecture/system-overview.md` todavía no existe; se crea con el primer slice.

## Restricciones importantes
- Un solo usuario; el acceso debe estar protegido aunque no haya registro ni cuentas.
- Hosting gratuito con servidor (el humano eligió Cloudflare Workers).
- La reproducción usa el reproductor integrado oficial de YouTube; algunos vídeos no permiten integrarse.
- La YouTube Data API v3 necesita una clave y tiene cuota diaria; la clave es un secreto y no se versiona.
- El sistema debe registrar los eventos que miden las hipótesis (ver Requisito para las specs en `vision.md`).

## Preguntas abiertas
- Nombre del producto: ¿es `epilog`?
- ADRs que recojan las decisiones de stack ya tomadas: TypeScript, pnpm, Cloudflare Workers, Hono, React, Vite con `@cloudflare/vite-plugin`, Vitest con `@cloudflare/vitest-pool-workers`, ESLint y Prettier.
- Almacenamiento del estado sincronizado (vistos, posiciones, eventos de métricas): pendiente de ADR (/adr o /plan-feature).
- Protección del acceso para un solo usuario: pendiente de ADR (/adr o /plan-feature).
- Fuente de los episodios (Data API, RSS o ambas) y cómo se actualiza el catálogo: pendiente de ADR (/adr o /plan-feature).
- Fronteras entre slices y qué se comparte: pendiente de ADR (/adr o /plan-feature).
- ORM o acceso a datos: depende del ADR de almacenamiento.
- Anatomía de un slice con Hono y React (`docs/engineering/conventions.md`).
- Nombres de los scripts de `package.json` (run, test, lint, typecheck, build) para `AGENTS.md`.
- Herramienta E2E (por ejemplo, Playwright) o ninguna en el MVP.
- Procedimiento de despliegue (manual con Wrangler o CI) y `docs/engineering/deployment.md`.
- ADR-0001 (Vertical Slice) sigue en Propuesto, sin fecha: ¿se acepta?
- `docs/product/glossary.md` no existe todavía.

## Dónde encontrar qué
- Visión e hipótesis: docs/product/vision.md
- Prioridades: docs/product/roadmap.md
- Slices: docs/product/features/
- Glosario: docs/product/glossary.md
- Decisiones: docs/architecture/decisions/
- Estado actual: docs/work/current-state.md
- Testing: docs/engineering/testing.md
- Política de AI: docs/engineering/ai-policy.md
