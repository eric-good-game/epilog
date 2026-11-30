# Convenciones de ingeniería

## Vertical Slice

Cada funcionalidad es un slice: `docs/product/features/<feature>.md` describe el qué y `src/features/<feature>/` lo implementa, con el mismo nombre.

## Anatomía de un slice

Stack decidido: TypeScript, Hono (API) y React (interfaz) en un solo Cloudflare Worker, compilado con Vite y `@cloudflare/vite-plugin`. Ver `docs/work/project-context.md`.

<!-- TODO(stack): definir cómo se reparten en el slice el código de Hono y el de React. Ejemplo orientativo: -->

```text
src/features/<feature>/
├── <feature>.handler.*      # endpoint o handler
├── <feature>.schema.*       # validación de entrada
├── <feature>.service.*      # lógica de negocio
├── <feature>.repository.*   # acceso a datos
└── <feature>.test.*         # tests del slice
```

## Qué puede compartirse entre slices

- Autenticación, acceso a base de datos, infraestructura y utilidades transversales, documentados en `docs/architecture/system-overview.md`.
- Un slice no importa código interno de otro slice.

## Proyectos organizados por capas

Solo las funcionalidades nuevas se construyen como slices; el código existente no se refactoriza de golpe.

## Caracteres invisibles

- Ningún archivo del proyecto contiene en crudo U+00A0, U+200B, U+2028, U+2029, U+202E, U+FEFF ni caracteres de control salvo `\n` y `\t`. Lo comprueba un test estático (`docs/engineering/testing.md`).
- En el código se escriben como escapes dentro de literales de cadena. En la documentación se nombran por su punto de código (U+00A0).
- Las herramientas de escritura del agente pueden convertir un escape en el carácter real. Si pasa, construye el carácter desde su punto de código (por ejemplo `String.fromCodePoint(0x00A0)`) en lugar de escribir el escape.
- Antes de cada commit, revisa los archivos tocados en busca de caracteres en crudo.

## Nombres

- Identificadores y archivos en inglés; términos del dominio según `docs/product/glossary.md`.
- Lint: ESLint con typescript-eslint y las reglas de hooks de React. Formato: Prettier. <!-- TODO(stack): configuración concreta de ESLint y Prettier -->
- <!-- TODO(stack): estilo de nombres de archivos y componentes -->
