# ADR-0001: Organizar el código y la entrega con Vertical Slice

- Estado: Propuesto
- Fecha: YYYY-MM-DD
- Origen: Modelo de trabajo AI-First

## Contexto
La AI trabaja mejor con contexto pequeño y localizado. Organizar por capas obliga a leer varias carpetas para entender una funcionalidad.

## Requisitos
- Cada funcionalidad debe poder especificarse, implementarse y verificarse de extremo a extremo.
- No se debe reestructurar el código existente de golpe.

## Opciones consideradas
### Opción A: Vertical Slice
- Ventajas: contexto localizado; mismo nombre en documentación y código; tareas entregables.
- Desventajas: riesgo de duplicación entre slices; requiere definir qué se comparte.
### Opción B: Arquitectura por capas
- Ventajas: familiar; separación técnica clara.
- Desventajas: una funcionalidad se reparte en muchas carpetas; más contexto por tarea.

## Decisión
Vertical Slice para código y entrega.

## Justificación
Reduce el contexto que necesita cada tarea y alinea specs, planes y código por funcionalidad.

## Consecuencias
### Beneficios
- La AI encuentra el contexto de un slice sin buscar.
### Trade-offs
- Lo transversal debe documentarse en system-overview.md.
### Riesgos
- Duplicación entre slices si no se define bien qué se comparte.

## Validación
Tras el primer slice real: tiempo de spec a merge y tasa de aprobación a la primera.
