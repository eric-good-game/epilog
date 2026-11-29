# Despliegue

- Última actualización: YYYY-MM-DD
- Trigger de actualización: cambia la forma de instalar o desplegar, el formato de los datos o el flujo de release.

[Qué significa "desplegar" en este proyecto: servidor, tienda, paquete, instalación local. La checklist vale para cualquier release; lo propio de cada versión (migraciones, hipótesis, rollback concreto) va en su entrada de CHANGELOG.md.]

## Flujo de release
1. Rama `release/<versión>` desde la rama principal.
2. Entrada en CHANGELOG.md (docs/templates/changelog.md) y versión del proyecto.
3. Con la aprobación del humano: commit con /commit, integración en la rama principal (AGENTS.md §7) y tag anotado `v<versión>` sobre ese commit.
4. Despliegue o instalación desde el tag, nunca desde un checkout de trabajo. Lo hace el humano, o la sesión con su aprobación explícita.

## Checklist

### Antes
- [ ] Tests, typecheck y build pasan en el commit del tag, con las versiones mínimas declaradas del runtime.
- [ ] La entrada de CHANGELOG.md está completa: migraciones, rollback e hipótesis a observar.
- [ ] La versión coincide en el proyecto, el CHANGELOG y el tag.

### Migraciones
- [ ] Si cambia el formato de los datos, la migración está implementada y probada y el CHANGELOG dice cómo se aplica. Si no, "Migraciones: no".

### Artefacto
- [ ] Se genera desde un worktree limpio en el tag (paquete, imagen o build), no desde la rama activa.
- [ ] El artefacto contiene solo lo necesario para ejecutar.

[Herramientas de desarrollo local: instalar desde un paquete fijo (por ejemplo `pnpm pack` y una instalación global del `.tgz`), no con un enlace al checkout (`pnpm link`, `npm link`), que cambia con cada tarea.]

### Copia de los datos
- [ ] Copia de los datos que usa la versión actual, o constancia de que no hay datos (primera instalación).

### Instalación o despliegue
[Comandos]

### Prueba de humo
- [ ] [Comandos o pasos, contra datos temporales cuando sea posible, y su resultado esperado.]

### Observabilidad
- [ ] Qué se mide y dónde, y qué hipótesis de vision.md se pueden observar con esta release.

### Rollback
1. [Volver a la versión anterior.]
2. [Restaurar los datos si hubo migración.]

### Después
- [ ] current-state.md recoge la release: versión, tag, fecha y resultado de la prueba de humo.
- [ ] Si la release cambia algo que Producto mide, aviso en docs/work/notices/.
