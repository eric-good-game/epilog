# Métricas

## Tareas
| Fecha | Slice | Tarea | Modo | Modelo | Resultado | Rechazos del diff | Hallazgos Critical/High | Revisión (min) | Consumo |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| YYYY-MM-DD | [feature] | [ID] | Delegado / Directo | [modelo] | Completado / Parcial / Bloqueado | 0 | 0 | 0 | [uso] |

Cómo se mide cada columna:
- **Modelo:** el de la sesión (Directo) o el del implementer (Delegado).
- **Rechazos del diff:** veces que el humano pide cambios después de ver el diff final (paso de aprobación de `/implement-task`). Los cambios que salen de `/review-code` no cuentan.
- **Hallazgos Critical/High:** los de la primera ejecución de `/review-code`, antes de los arreglos.
- **Revisión (min):** minutos de trabajo del humano en la tarea, desde que lanza `/implement-task` hasta que aprueba el commit: leer propuestas y diffs, responder preguntas, la revisión previa a implementar, pedir cambios y las pruebas manuales. No incluye la espera mientras el agente trabaja. Es una estimación del humano; `/implement-task` se la pide. Nunca el tiempo del agente.
- **Consumo:** el valor de `/usage` (o `/cost`) al terminar la tarea; "no medido" si no se pudo obtener.

## Slices
| Slice | Commit de la spec | Integración en la rama principal | Días | Defectos en producción |
| --- | --- | --- | --- | --- |
| [feature] | YYYY-MM-DD | YYYY-MM-DD | 0 | 0 |

- **Commit de la spec:** fecha del commit del tag `<feature>-spec`.
- **Integración:** fecha del merge (o del PR) en la rama principal.
- **Días:** días naturales entre las dos fechas.
- **Defectos en producción:** defectos del slice encontrados después de la integración.
