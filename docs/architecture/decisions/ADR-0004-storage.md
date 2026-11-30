# ADR-0004: Almacenamiento en Cloudflare D1 para el catálogo, el estado sincronizado y los eventos de métricas

- Estado: Aceptado
- Fecha: 2026-11-30
- Origen: /plan-feature episode-catalog (avisos de Producto A-04 y A-01;
  spec de episode-catalog RF6, RF7, RF10, RF11, RF13, CA12 y CA13).
  Comparación de opciones de software-architect; límites verificados en la
  documentación de Cloudflare el 2026-11-30.
- Revisión: Producto lo revisó con /adr el 2026-11-30 (cobertura de RF6, RF7,
  RF10, RF11 y CA12, riesgos visibles para el dueño y validaciones medibles).
  No cambió ninguna de las 8 decisiones. Lo que Producto añadió sigue marcado
  con su origen.
- Aceptación: el humano lo aceptó el 2026-11-30, junto con los añadidos de
  Producto y la propuesta del aviso P-06 (RF13 y CA13).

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
- Un episodio se identifica por el ID de su vídeo en YouTube, de modo que el
  estado que le asocien los slices siguientes sobrevive a que se oculte
  (RF7). Propuesto por Producto; aceptado por el humano (P-06).
- Un episodio oculto que vuelve a estar disponible se vuelve a mostrar con el
  mismo registro y el estado que tenía, sin filas duplicadas (RF13, CA13).
- Una actualización fallida o incompleta deja los datos anteriores intactos y
  queda registrada (RF11); una descarga parcial nunca marca episodios como
  quitados.
- Se puede consultar la fecha de la última actualización correcta (RF10). Una
  ejecución fallida o que no llega a cerrarse no la cambia (CA9).
- Abrir el catálogo solo lee de la base: no llama a YouTube (CA12).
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
     inserta los nuevos, actualiza los que cambiaron, vuelve a marcar como
     disponibles los que ya existían y reaparecen (sin insertarlos de nuevo;
     RF13, aviso P-06), marca como no disponibles los que faltan (sin
     borrarlos) y cierra la ejecución como correcta.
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

### Cobertura de la spec de episode-catalog
Añadido por Producto.

| Requisito | Lo cubre | Se valida en |
| --- | --- | --- |
| RF6: actualización automática cada 24 h como mucho | Decisión 5 (Cron Trigger); la frecuencia queda pendiente (ver Riesgos) | V2, V3 |
| RF7: deja de mostrarse y conserva el registro | Decisión 5 (marcar sin borrar); identidad por ID de vídeo (Requisitos) | V2 |
| RF10: fecha y hora de la última actualización correcta | Decisión 5 (`catalog_update_runs`) | V2 |
| RF11: datos anteriores intactos y fallo en los logs | Decisión 5 (descarga completa y un solo `batch`) | V2, V3 |
| RF13 / CA13: un episodio oculto que vuelve se vuelve a mostrar | Decisión 5 (se vuelve a marcar como disponible en el mismo `batch`); identidad por ID de vídeo (Requisitos) | V2 |
| CA12: menos de 2 s con 1000 episodios y sin llamar a YouTube | Decisiones 1 y 8 (se sirve de D1, sin réplicas) | V2, V4 |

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

#### Riesgos que ve el dueño
Añadidos por Producto; aceptados por el humano con el ADR.
- **Una ejecución fallida retrasa los episodios nuevos hasta la siguiente.**
  Si el Cron Trigger corre una vez al día, un solo fallo incumple CA5 (el
  episodio aparece en menos de 24 h). La frecuencia no está decidida.
  Mitigación: fijarla en ADR-0005, que conoce la cuota de la fuente, de modo
  que un fallo aislado no incumpla CA5.
- **Un fallo persistente en una sola lista bloquea los 3 podcasts.** La
  decisión 5 exige descargar toda la fuente, así que una lista que falla
  siempre (borrada, privada, error de la fuente) congela todo el catálogo. El
  dueño solo lo nota porque la fecha de RF10 deja de avanzar. Mitigación: el
  registro de la ejecución y el log dicen qué lista falló (V2).
- **Una descarga que la fuente da por completa pero llega vacía o recortada
  oculta episodios en masa.** No se pierden (RF7), pero dejan de verse hasta
  la siguiente ejecución correcta. Mitigación: ADR-0005 define qué cuenta como
  descarga completa.
- **Una invocación cortada por la plataforma (CPU, subpeticiones) no cierra
  su registro ni escribe su propio log**, y RF11 pide que el fallo conste en
  los logs. Mitigación: una ejecución sin cerrar cuenta como fallida para
  RF10, y el corte debe verse en los logs de Workers (V3).
- **Superar el límite diario de filas de D1 deja el catálogo sin abrir** hasta
  las 00:00 UTC (18:00 en Ciudad de México): las consultas fallan, no
  devuelven datos anteriores. El riesgo crece con la posición de reproducción
  (playback-progress). Mitigación: V3 y V5 miden el uso con margen.
- **Latencia desde México.** D1 no tiene región en Latinoamérica, así que cada
  apertura del catálogo y cada guardado de posición cruzan hasta la región
  primaria. Mitigación: servir el catálogo con pocas consultas y medir CA12 en
  remoto desde México (V4), no en local.
- **Desplegar sin aplicar antes una migración remota** rompe el catálogo para
  el dueño, porque las migraciones remotas son manuales (decisión 4).
  Mitigación: un paso explícito en la checklist de despliegue
  (`docs/engineering/deployment.md`, todavía sin crear).
- **Si la actualización se reparte en varias ejecuciones con staging**, el
  dueño podría ver un catálogo a medio actualizar. Mitigación: el catálogo
  visible solo cambia en el `batch` final, como en la decisión 5.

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
Producto concretó V2 a V5 con umbrales y forma de medir; el humano los aceptó
con el ADR.

- **V2, tests automáticos (pasan todos en `vitest-pool-workers`):**
  - Un fallo a mitad de la descarga deja el catálogo igual que antes, la
    ejecución cerrada como fallida y un log que dice qué lista falló (RF11).
  - Una descarga parcial no marca ningún episodio como no disponible (RF7).
  - Un episodio que falta en una descarga completa queda marcado como no
    disponible, no se muestra y su fila, con el mismo ID de vídeo, sigue en la
    base (RF7, CA6).
  - Un episodio marcado como no disponible que vuelve a aparecer en una
    descarga completa se vuelve a mostrar, con el mismo registro y sin filas
    duplicadas (RF13, CA13; aviso P-06).
  - Ninguna ruta del código borra filas de episodios.
  - La fecha de RF10 es la de la última ejecución correcta; una ejecución
    fallida o sin cerrar no la cambia (RF10, CA9).
  - Ni el registro de la ejecución ni los logs contienen la clave de la
    fuente.
  - Con `fetch` hacia YouTube bloqueado, el endpoint del catálogo responde con
    los datos guardados (CA12).
  - Todas las migraciones se aplican desde una base vacía.
- **V3, en remoto, durante episode-catalog,** con el catálogo completo:
  - En 3 ejecuciones del Cron Trigger seguidas, ninguna supera los 10 ms de
    CPU ni las 50 subpeticiones, según Workers Logs. Los valores medidos se
    anotan en el handoff.
  - Un `batch` con una sentencia fallida no deja ningún cambio.
  - Una ejecución forzada a pasarse del límite de CPU queda como fallida para
    RF10 y el corte consta en Workers Logs (RF11).
  - Según el dashboard de D1, una ejecución completa más 10 aperturas del
    catálogo usan menos del 10 % de las filas leídas y escritas diarias.
- **V4, CA12, en remoto:** con 1000 episodios sembrados, desde el navegador
  del dueño en México, con conexión doméstica y la caché vacía, la mediana de
  5 cargas hasta que la lista es visible es menor de 2 s. En la pestaña de red
  no hay peticiones a YouTube salvo las miniaturas.
- **V5, en producción:** durante 7 días seguidos no falla ninguna consulta
  por límites, el día de más uso queda por debajo del 50 % de cada límite
  diario de D1 y de Workers, y la fecha de RF10 nunca tiene más de 24 h.
