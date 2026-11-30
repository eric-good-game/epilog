# Estado actual del proyecto

- Última actualización: 2026-11-30
- Estado general: Bootstrap hecho; sin código.

## Slices implementados
- Sin slices implementados.

## En progreso
- episode-catalog: en planificación (/plan-feature), a la espera de ADR-0005 y ADR-0003 antes de escribir el plan.

## Problemas conocidos
- Ninguno.

## Deuda técnica
- Ninguna.

## Cambios recientes de arquitectura
- ADR-0001: Organizar el código y la entrega con Vertical Slice (aceptado el 2026-11-29).
- ADR-0002: Stack técnico base (aceptado el 2026-11-30).
- ADR-0004: Almacenamiento en Cloudflare D1 con Drizzle para el catálogo, el estado sincronizado y los eventos de métricas (aceptado el 2026-11-30).

## Riesgos actuales
- Los riesgos de producto están en `docs/product/vision.md` (sección Riesgos).
- episode-catalog está bloqueado por 2 ADRs pendientes: fuente de los episodios (ADR-0005) y protección del acceso (ADR-0003). ADR-0003 bloquea también la sincronización entre dispositivos.
- Límites del plan gratuito para la actualización programada (10 ms de CPU y 50 subpeticiones por invocación, D1 incluida): ver Riesgos de ADR-0004; ADR-0005 debe contar las llamadas.
