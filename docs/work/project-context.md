# Contexto del proyecto

- Última actualización: 2026-11-30
- Rama principal: `main` (protegida; se integra por pull request en `origin`, github.com/eric-good-game/epilog).

## Producto
- Nombre: epilog.
- Descripción: sitio personal que reúne en un solo catálogo los episodios de varios podcasts publicados en YouTube y los reproduce con el reproductor integrado oficial de YouTube, con cola aleatoria, orden y filtros propios, estado visto/no visto y posición de reproducción sincronizada entre dispositivos.
- Problema: en YouTube, tratar varios podcasts como una colección propia es poco intuitivo, tedioso o exige YouTube Premium.
- Usuarios: una única persona, el dueño del sitio, en ordenador o tablet y desde varios dispositivos.
- Etapa: Desarrollo (sin código todavía).

Hipótesis, umbrales, alcance del MVP y riesgos: `docs/product/vision.md`.

## Stack
Decidido por el humano el 2026-11-29. Registrado en ADR-0002 (`docs/architecture/decisions/ADR-0002-stack.md`, aceptado el 2026-11-30).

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
Vertical Slice (ADR-0001, aceptado el 2026-11-29): cada funcionalidad se especifica en `docs/product/features/<feature>.md` y se implementa en `src/features/<feature>/`. API (Hono) y SPA (React) viven en un solo Worker. `docs/architecture/system-overview.md` todavía no existe; se crea con el primer slice.

## Restricciones importantes
- Un solo usuario; el acceso debe estar protegido aunque no haya registro ni cuentas.
- Hosting gratuito con servidor (el humano eligió Cloudflare Workers).
- La reproducción usa el reproductor integrado oficial de YouTube; algunos vídeos no permiten integrarse.
- La YouTube Data API v3 necesita una clave y tiene cuota diaria; la clave es un secreto y no se versiona.
- El sistema debe registrar los eventos que miden las hipótesis (ver Requisito para las specs en `vision.md`).

## Preguntas abiertas
- episode-catalog está bloqueado por 3 ADRs, con número reservado el 2026-11-30:
  - ADR-0003, protección del acceso para un solo usuario. El sitio está protegido desde episode-catalog, no desde playback-progress (decidido por el humano; aviso de Producto A-01).
  - ADR-0004, almacenamiento: estado sincronizado (vistos, posiciones, eventos de métricas) y además el catálogo y su actualización programada (aviso de Producto A-04).
  - ADR-0005, fuente de los episodios (Data API, RSS o ambas) y su actualización. Debe cubrir el historial completo de cada lista, la duración de cada vídeo, cómo distinguir un Short y una actualización programada dentro de la cuota gratuita (aviso de Producto A-03).
- Fronteras entre slices y qué se comparte: pendiente de ADR (/adr o /plan-feature).
- ORM o acceso a datos: depende del ADR de almacenamiento.
- Anatomía de un slice con Hono y React (`docs/engineering/conventions.md`).
- Nombres de los scripts de `package.json` (run, test, lint, typecheck, build) para `AGENTS.md`.
- Herramienta E2E (por ejemplo, Playwright) o ninguna en el MVP.
- Procedimiento de despliegue (manual con Wrangler o CI) y `docs/engineering/deployment.md`.

## Dónde encontrar qué
- Visión e hipótesis: docs/product/vision.md
- Prioridades: docs/product/roadmap.md
- Slices: docs/product/features/
- Glosario: docs/product/glossary.md
- Decisiones: docs/architecture/decisions/
- Estado actual: docs/work/current-state.md
- Testing: docs/engineering/testing.md
- Política de AI: docs/engineering/ai-policy.md
