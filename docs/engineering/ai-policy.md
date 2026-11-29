# Política de AI

Esta política se escribe una sola vez; `.claude/settings.json` (y en el futuro la configuración de otras herramientas) la implementa.

## Bloqueado

- Leer `.env`, archivos de secretos, claves o credenciales.
- Force push.
- Acceso a credenciales de producción.

## Requiere aprobación humana

- Instalar o actualizar dependencias.
- Migraciones de datos.
- Cambios en producción y despliegues.
- Borrado de datos, archivos o recursos.
- Cambios de permisos y de controles de seguridad.
- Cambios de infraestructura.
- Commits y push (por ahora, aprobación separada de la del diff).
- Merge a la rama del slice.
- Integración en la rama principal: por PR si hay remote; sin remote, `git merge --ff-only` local con aprobación explícita de ese merge.
- Borrar ramas (solo `git branch -d`, tras su integración) y crear tags.

## Permitido

- Leer el repositorio (salvo lo bloqueado).
- Ejecutar tests, lint, typecheck y build.
- Escribir documentación de trabajo en `docs/work/` (tras validar el piloto).

## Por proveedor

| Proveedor | Qué puede recibir |
| --- | --- |
| Anthropic (Claude, Claude Code) | Código y documentación del repositorio |
| Otros (futuro, p. ej. DeepSeek) | TODO: definir antes de integrarlos |

<!-- TODO(proyecto): indicar datos de clientes, código propietario o requisitos de cumplimiento que limiten lo anterior. -->
