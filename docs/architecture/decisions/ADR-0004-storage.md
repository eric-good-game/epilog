# ADR-0004: Almacenamiento en Cloudflare D1 para el catálogo, el estado sincronizado y los eventos de métricas

- Estado: Propuesto
- Fecha: 2026-11-30
- Origen: /plan-feature episode-catalog (avisos de Producto A-04 y A-01;
  spec de episode-catalog RF6, RF7, RF10, RF11 y CA12). Comparación de
  opciones de software-architect; límites verificados en la documentación de
  Cloudflare el 2026-11-30.

## Contexto
episode-catalog necesita guardar el catálogo en el servidor: se sirve sin
consultar YouTube (CA12), se actualiza de forma programada (RF6), conserva los
episodios que ya no se muestran (RF7) y conserva los datos anteriores si una
actualización falla (RF11). Los slices siguientes necesitan, además, el estado
sincronizado entre dispositivos (vistos y posición de reproducción) y los
eventos que miden las hipótesis de `docs/product/vision.md`.

ADR-0002 fija un solo Cloudflare Worker en el plan gratuito, así que el
almacenamiento tiene que poder usarse desde Workers.

Lo que este ADR no decide:
- La fuente de los episodios y cuántas llamadas hace cada actualización
  (ADR-0005).
- La protección del acceso (ADR-0003). D1 no condiciona esa decisión; si
  necesita sesiones en el servidor, caben en esta base.
- Dónde vive el esquema de cada slice y cómo lee un slice las tablas de otro:
  depende del ADR de fronteras entre slices, todavía pendiente.

## Requisitos
- Hasta unos 1000 episodios de 3 listas, con su estado y sus eventos.
- Consultas con orden, filtros y cruces entre catálogo, estado y eventos
  (sort-filter, shuffle-queue, hipótesis H2).
- Nunca se borra un episodio: se marca su disponibilidad (RF7).
- Una actualización fallida o incompleta deja los datos anteriores intactos y
  queda registrada (RF11); una descarga parcial nunca marca episodios como
  quitados.
- Se puede consultar la fecha de la última actualización correcta (RF10).
- Actualización automática al menos cada 24 h (RF6), dentro del plan gratuito.
- El catálogo se sirve en menos de 2 s con 1000 episodios (CA12).
- La posición se escribe cada pocos segundos y se lee poco después desde otro
  dispositivo: consistencia fuerte.
- Testeable con `@cloudflare/vitest-pool-workers` y desarrollable en local con
  `@cloudflare/vite-plugin`.
- Migraciones versionadas: cada slice añade sus tablas sin romper las existentes.

## Opciones consideradas
### Opción A: Cloudflare D1
- Ventajas: SQL con índices y joins; binding nativo del Worker, sin
  credenciales; consistencia fuerte sin réplicas de lectura; `batch()` es una
  transacción; migraciones con `wrangler d1 migrations`; Time Travel; soporte
  nativo en vitest-pool-workers y Miniflare; Drizzle lo soporta.
- Desventajas: sin transacciones interactivas (la atomicidad es por lote);
  límites por invocación y por día en el plan gratuito; una sola región
  primaria.

### Opción B: Workers KV
- Ventajas: lecturas muy rápidas en el borde; API trivial; TTL nativo.
- Desventajas: consistencia eventual (una posición guardada en un dispositivo
  puede no verse en otro); sin consultas ni transacciones entre claves; el
  límite de escrituras diarias del plan gratuito limita la posición de
  reproducción.

### Opción C: Durable Objects con almacenamiento SQLite
- Ventajas: consistencia fuerte; transacciones reales de cualquier tamaño;
  alarmas.
- Desventajas: más código (clase, stub, RPC) y migraciones propias; con un
  solo usuario, todos los slices pasarían por un único objeto central, lo que
  choca con Vertical Slice.

### Opción D: base externa (Turso/libSQL o Neon Postgres)
- Ventajas: transacciones interactivas; menos dependencia de Cloudflare.
- Desventajas: un segundo proveedor y una credencial; cada consulta es una
  subpetición que compite con las llamadas a YouTube; los tests no pueden
  levantar la base dentro del runtime de Workers.

## Decisión
Decidido por el humano el 2026-11-30, a propuesta de software-architect:

1. **Motor:** Cloudflare D1 (opción A).
2. **Una sola base D1** para el catálogo, el estado sincronizado, los eventos
   de métricas y, si ADR-0003 las necesita, las sesiones.
3. **Acceso a datos:** Drizzle ORM (`drizzle-orm/d1`), con `drizzle-kit` para
   generar el SQL de las migraciones. Instalar las dependencias requiere
   aprobación humana en su momento (`docs/engineering/ai-policy.md`).
4. **Migraciones:**
   - Un único directorio lineal `migrations/` en la raíz, con SQL generado por
     drizzle-kit y revisado en el PR.
   - Se aplican con `wrangler d1 migrations apply` en local y con
     `applyD1Migrations` en los tests.
   - En remoto se aplican a mano antes de desplegar, con aprobación humana y
     un `wrangler d1 export` previo.
   - Solo hacia delante y aditivas mientras sea posible.
5. **Actualización programada:**
   - Un Cron Trigger en el mismo Worker.
   - Cada ejecución abre un registro en `catalog_update_runs` y descarga toda
     la fuente.
   - Si la descarga no está completa, la ejecución se cierra como fallida y no
     se toca el catálogo.
   - Si está completa, se calcula el diff y se escribe en un solo `batch`:
     inserta los nuevos, actualiza los que cambiaron, marca como no
     disponibles los que faltan (sin borrarlos) y cierra la ejecución como
     correcta.
   - RF10 lee la última ejecución correcta.
   - Si el lote no cabe en los límites de D1, se usa una tabla de staging; la
     importación inicial puede sembrarse con `wrangler d1 execute`.
6. **Eventos de métricas:** en la misma base, en tablas de solo inserción, sin
   borrar nada. Qué tabla pertenece a qué slice lo deciden playback-progress y
   shuffle-queue.
7. **Posición de reproducción:** un upsert de una fila por episodio, no un
   registro de eventos. La resolución de conflictos entre dispositivos, el
   ritmo de escritura y el guardado al pausar o cerrar los decide la spec de
   playback-progress.
8. **Consistencia y ubicación:** sin réplicas de lectura. Sin location hint:
   D1 crea la base cerca de donde se pide su creación. El humano está en
   México, y D1 no tiene región en Latinoamérica.

## Justificación
D1 es la única opción que cumple a la vez la consistencia fuerte, las
consultas SQL, el plan gratuito, un solo proveedor y los tests en el mismo
runtime que producción. Las ventajas de Durable Objects (transacciones de
cualquier tamaño) no hacen falta: un `batch` cuenta como una sola consulta
y es transaccional (ver Validación). Una sola base permite cruzar eventos y
estado (H2) sin coste con este volumen. Drizzle da tipos compartidos entre API
y SPA y genera el SQL de migración que aplica wrangler.

## Consecuencias
### Beneficios
- Un binding (`DB`), una base y un directorio de migraciones.
- Los tests del acceso a datos y de la actualización programada corren en el
  mismo runtime que producción.
- Recuperación a cualquier minuto de los últimos 7 días (Time Travel) además
  del export previo a cada migración remota.

### Trade-offs
- Sin transacciones interactivas: toda escritura que deba ser atómica se
  agrupa en un `batch`.
- Aparece la primera pieza compartida entre slices (binding, cliente y
  migraciones). Hay que documentarla en `docs/architecture/system-overview.md`
  cuando se cree.
- Dos dependencias nuevas (`drizzle-orm`, `drizzle-kit`).

### Riesgos
- **CPU de 10 ms por invocación del Cron Trigger en el plan gratuito.** El
  tiempo de espera de red no cuenta como CPU, pero analizar la respuesta de la
  fuente y calcular el diff de unos 1000 episodios sí. Mitigación: medirlo en
  la validación V3; si no cabe, repartir la actualización en varias ejecuciones
  con staging.
- **50 subpeticiones por invocación en el plan gratuito, y las consultas a D1
  cuentan como subpeticiones.** Se suman a las llamadas a YouTube de cada
  actualización. ADR-0005 debe contar cuántas llamadas hace una actualización
  completa y dejar margen para D1.
- **Índices y filas escritas.** Cada escritura en una columna indexada cuenta
  como una fila escrita más. Con la posición cada pocos segundos sigue muy por
  debajo de 100 000 filas al día, pero conviene no indexar las columnas que se
  escriben a menudo.
- **Que la clave de la fuente acabe en los logs o en `catalog_update_runs`**
  (la Data API la lleva en la URL). Mitigación: sanear URLs y mensajes antes
  de guardarlos o registrarlos, con un test.
- **Que una descarga parcial marque episodios como quitados** y rompa RF7.
  Mitigación: el paso de "descarga completa" de la decisión 5, con un test.
- **Dependencia de Cloudflare**, ya aceptada en ADR-0002.

## Validación
- **V1, límites del plan gratuito (hecha el 2026-11-30).** Verificados en la
  documentación de Cloudflare:
  - D1 (`/d1/platform/limits/`, `/d1/platform/pricing/`): 5 millones de filas
    leídas y 100 000 escritas al día (se reinician a las 00:00 UTC; al
    superarlas, las consultas fallan), 500 MB por base, 5 GB por cuenta, 10
    bases, 50 consultas por invocación, 100 parámetros por consulta y 100 KB
    por sentencia.
  - Un `db.batch()` cuenta como una sola consulta para el límite por
    invocación, y sus sentencias se ejecutan como una transacción: si una
    falla, se revierte toda la secuencia (`/d1/worker-api/d1-database/`). La
    misma página dice también que D1 funciona en auto-commit; la validación V3
    confirma el comportamiento real.
  - Workers (`/workers/platform/limits/`): 10 ms de CPU por petición HTTP y
    por Cron Trigger, 50 subpeticiones por invocación (D1 cuenta), 100 000
    peticiones al día y 5 Cron Triggers por cuenta.
  - Time Travel: 7 días en el plan gratuito (`/d1/reference/time-travel/`).
  - Location hints: `wnam`, `enam`, `weur`, `eeur`, `apac`, `oc`; no hay
    región en Sudamérica. Sin hint, la base se crea cerca de donde se pide
    (`/d1/configuration/data-location/`).
- **V2, tests:** un fallo a mitad de la descarga deja el catálogo intacto y la
  ejecución fallida; una descarga parcial no marca episodios como quitados;
  nunca se borra un episodio; RF10 devuelve la última ejecución correcta;
  todas las migraciones se aplican desde una base vacía.
- **V3, en remoto, durante episode-catalog:** una actualización completa
  cabe en 10 ms de CPU y 50 subpeticiones; un `batch` con una sentencia
  fallida no deja cambios; el dashboard de D1 muestra filas leídas y escritas
  dentro de los límites.
- **V4:** con 1000 episodios sembrados, el catálogo se sirve en menos de 2 s
  (CA12).
- **V5:** una semana en producción con el uso de D1 y Workers por debajo del
  plan gratuito.
