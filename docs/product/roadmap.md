# Roadmap

- Última actualización: 2026-11-29

Por slice, sin tareas: el avance de las tareas está en `docs/work/current-state.md`.

## Ahora
- episode-catalog — En planificación — spec en feature/episode-catalog
  (docs/product/features/episode-catalog.md)
  - La planificación necesita los ADRs de protección del acceso, fuente de
    episodios y almacenamiento: avisos A-01, A-03 y A-04 en
    feature/episode-catalog (docs/product/notices/episode-catalog.md).

## Siguiente
- playback-progress — Por especificar
  - Reproductor integrado, posición guardada, marcado visto automático y
    manual, sincronía entre dispositivos y registro de eventos para H1–H3.
  - Preguntas para su spec: cuándo cuenta como visto (origen: vision.md,
    Preguntas abiertas). La protección del acceso pasó a episode-catalog.
- sort-filter — Por especificar
  - Ordenar por fecha o duración; filtrar por podcast y ocultar vistos.
- shuffle-queue — Por especificar
  - Cola aleatoria con varios podcasts que salta los vistos y registra su
    origen para H4.
  - Preguntas para su spec: si se eligen los podcasts que entran en la cola
    (origen: vision.md, Preguntas abiertas).

## Después
- Añadir y quitar podcasts desde la interfaz.
- Escuchar en el móvil con la pantalla bloqueada (requiere otra fuente de audio).
- Avisos de nuevos episodios.
- Estadísticas de consumo visibles.
- Varios usuarios.

## Bloqueado
- (ninguno)

## Completado
- (ninguno)
