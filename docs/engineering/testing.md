# Testing

- Última actualización: 2026-11-29
- Trigger de actualización: cambia la herramienta de test, la estructura de los tests o una regla de esta página.
- Herramienta: Vitest con `@cloudflare/vitest-pool-workers`, para que los tests del backend corran en el runtime de Workers. Configuración: TODO (todavía no existe).

## Comandos
- TODO: se definen al crear `package.json`. Deben coincidir con `AGENTS.md`, sección Commands.

## Estructura
- TODO: depende de la anatomía de un slice (`conventions.md`). Herramienta E2E sin decidir.

## Tests estáticos
Tests que leen el repositorio en lugar de ejecutar código.

- **Caracteres invisibles** (obligatorio según `conventions.md`; TODO: implementarlo): falla si algún archivo de código, test o documentación contiene en crudo U+00A0, U+200B, U+2028, U+2029, U+202E, U+FEFF o caracteres de control distintos de `\n` y `\t`.
  - Recorre solo los archivos que git no ignora (`git ls-files --cached --others --exclude-standard`), nunca el disco: así no lee `.DS_Store`, `node_modules` ni artefactos de build.
  - Informa archivo, línea y punto de código de cada carácter encontrado.
- **Fronteras entre slices** (opcional): falla si un slice importa código interno de otro. Pendiente de decidir; depende del ADR de fronteras entre slices.

## Criterios no funcionales
TODO.

## Reglas
- Los tests no tocan datos reales del usuario ni dependen del entorno de quien los ejecuta.
- Los tests no llaman a la YouTube Data API real ni usan una clave real.
