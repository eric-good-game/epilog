# Testing

- Última actualización: YYYY-MM-DD
- Trigger de actualización: cambia la herramienta de test, la estructura de los tests o una regla de esta página.
- Herramienta: [framework de test]. Configuración: [archivo].

## Comandos
- [comando]: [qué ejecuta]. Deben coincidir con `AGENTS.md`, sección Commands.

## Estructura
- [ruta o patrón]: [unit / integración / E2E / estáticos], [qué cubren].

## Tests estáticos
Tests que leen el repositorio en lugar de ejecutar código.

- **Caracteres invisibles** (recomendado si el proyecto valida o transforma texto): falla si algún archivo de código, test o documentación contiene en crudo U+00A0, U+200B, U+2028, U+2029, U+202E, U+FEFF o caracteres de control distintos de `\n` y `\t` (ver `conventions.md`).
  - Recorre solo los archivos que git no ignora (`git ls-files --cached --others --exclude-standard`), nunca el disco: así no lee `.DS_Store`, `node_modules` ni artefactos de build.
  - Informa archivo, línea y punto de código de cada carácter encontrado.
- **Fronteras entre slices** (opcional): falla si un slice importa código interno de otro. Mantenlo proporcionado: una comprobación sencilla de rutas de import suele bastar en un MVP.

## Criterios no funcionales
[Cómo se mide cada requisito no funcional que tenga test: rendimiento, red, seguridad. Las medidas van aquí, no en un handoff.]

## Reglas
- Los tests no tocan datos reales del usuario ni dependen del entorno de quien los ejecuta.
- [Reglas propias del proyecto]
