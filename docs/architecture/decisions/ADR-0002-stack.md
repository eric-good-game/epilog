# ADR-0002: Stack técnico base

- Estado: Aceptado
- Fecha: 2026-11-30
- Origen: bootstrap del proyecto (stack decidido por el humano el 2026-11-29, recogido en `docs/work/project-context.md`); redactado durante /plan-feature episode-catalog.
- Revisión: Producto no lo revisó con /adr. El humano lo aceptó directamente
  porque es puramente técnico y la decisión ya estaba tomada.

## Contexto
El humano decidió el stack el 2026-11-29, durante el bootstrap, pero la
decisión solo está en `project-context.md`, que la marca como "Pendiente de
registrar en ADRs". Este ADR la registra para que los planes de los slices
puedan citarla.

Lo que este ADR no decide (tiene su propio ADR o sigue abierto):
- Base de datos y ORM: ADR de almacenamiento.
- Autenticación: ADR de protección del acceso.
- Herramienta E2E.
- Procedimiento de despliegue (manual con Wrangler o CI).
- Anatomía de un slice con Hono y React (`docs/engineering/conventions.md`).

## Requisitos
Restricciones de `project-context.md` y `docs/product/vision.md`:
- Hosting gratuito con servidor, porque hay que guardar la clave de la YouTube
  Data API como secreto y sincronizar el estado entre dispositivos.
- Un solo usuario y tráfico mínimo.
- Arquitectura Vertical Slice (ADR-0001): API e interfaz de un mismo slice
  viven juntas en `src/features/<feature>/`.
- Lo mantiene una persona con ayuda de la AI, así que conviene un solo
  lenguaje y un solo despliegue.

## Opciones consideradas
Las alternativas no quedaron registradas en el bootstrap. Implementación
redactó la comparación siguiente al escribir este ADR, y el humano confirmó el
2026-11-30 que refleja lo que valoró.

### Opción A: un solo Cloudflare Worker con Hono (API) y React (SPA), en TypeScript
- Ventajas: plan gratuito con servidor y secretos; un solo artefacto que
  desplegar; un solo lenguaje para frontend y backend, con tipos compartidos;
  Vite con `@cloudflare/vite-plugin` ejecuta el código en el runtime de
  Workers también en desarrollo; Vitest con `@cloudflare/vitest-pool-workers`
  prueba el backend en ese mismo runtime.
- Desventajas: el runtime de Workers no es Node completo (algunas
  dependencias no funcionan); límites del plan gratuito (CPU por petición,
  peticiones diarias y subpeticiones); depende de un único proveedor.

### Opción B: SPA estática y backend en un servicio aparte (por ejemplo, un servidor Node en un hosting gratuito)
- Ventajas: runtime Node completo; más libertad para elegir librerías.
- Desventajas: dos despliegues y dos configuraciones; los hostings gratuitos
  con servidor Node suelen suspender el servicio en reposo (arranque lento);
  CORS o un proxy entre dominios.

### Opción C: framework full-stack (por ejemplo, Next.js o Remix) desplegado en Workers
- Ventajas: enrutado y renderizado en servidor integrados.
- Desventajas: más complejidad de la que necesita una SPA de un solo usuario;
  el adaptador para Workers añade una capa más que puede fallar.

## Decisión
Decidido por el humano el 2026-11-29 (`project-context.md`, sección Stack):
- Lenguaje: TypeScript.
- Gestor de paquetes: pnpm.
- Frontend: React, compilado con Vite y `@cloudflare/vite-plugin`; la SPA se
  sirve como archivos estáticos del mismo Worker.
- Backend: Hono, en Cloudflare Workers.
- Infraestructura y despliegue: Cloudflare Workers.
- Testing: Vitest con `@cloudflare/vitest-pool-workers`.
- Lint y formato: ESLint (typescript-eslint, reglas de hooks de React) y
  Prettier.

## Justificación
Redactada por Implementación; el humano confirmó el 2026-11-30 que refleja lo
que valoró. La opción A cumple todos los requisitos con un solo lenguaje, un solo artefacto
y un solo despliegue gratuito con servidor. Además, un Worker con API y SPA
encaja con Vertical Slice: el código de Hono y de React de un slice puede vivir
en la misma carpeta.

## Consecuencias
### Beneficios
- Un solo `pnpm install`, un solo build y un solo despliegue.
- Tipos compartidos entre la API y la interfaz de cada slice.
- Los tests del backend corren en el mismo runtime que producción.

### Trade-offs
- Las dependencias del backend tienen que ser compatibles con Workers.
- El almacenamiento queda limitado en la práctica a lo que se pueda usar desde
  Workers (lo decide el ADR de almacenamiento).

### Riesgos
- Límites del plan gratuito de Workers (CPU por petición, peticiones diarias,
  subpeticiones). Afecta sobre todo a la actualización programada del catálogo;
  lo debe tener en cuenta el ADR de la fuente de episodios.
- Dependencia de Cloudflare: cambiar de proveedor obligaría a revisar el
  despliegue y el acceso a datos.

## Validación
- El primer slice (episode-catalog) se compila, se prueba y se despliega con
  este stack sin pasarse del plan gratuito.
- Los scripts de `package.json` (run, test, lint, typecheck, build) quedan
  definidos y registrados en `AGENTS.md` (sección 6).
