# Visión del producto

- Última actualización: 2026-11-29

## Problema
Sigo varios podcasts que se publican en YouTube, pero tratarlos allí como una
colección propia (mezclarlos en una sola cola, ordenarlos a mi manera, ver de un
vistazo cuáles ya vi y retomar cada episodio donde lo dejé, desde cualquiera de
mis dispositivos) es poco intuitivo, tedioso o exige YouTube Premium.

## Usuarios
- Principal: una única persona (el dueño del sitio) que **ve** podcasts de
  YouTube en vídeo, en ordenador o tablet, desde varios dispositivos.
- Secundarios: ninguno en el MVP.

## Propuesta de valor
Un sitio personal que reúne los episodios de mis podcasts de YouTube en un solo
catálogo, los reproduce con el reproductor oficial de YouTube y hace fácil lo que
en YouTube es tedioso: una cola aleatoria con varios podcasts que salta lo ya
visto, orden y filtros propios, un estado visto/no visto claro y editable, y la
posición de reproducción guardada y sincronizada entre dispositivos.
Todo eso se hace en uno o dos clics y sin YouTube Premium.

Podcasts iniciales:
- "Tú de Ciencias y yo de Letras", del canal de Podimo.
- "Hablando en Rata", de su propio canal.
- "Tengo miedo", del canal "Permítame ser franco".

## Alcance del MVP
### Incluye
- Catálogo con los episodios de los 3 podcasts iniciales, sacados de YouTube y
  actualizados con los nuevos episodios.
- Lista de podcasts configurada, no editable desde la interfaz.
- Reproducción dentro del sitio con el reproductor integrado oficial de YouTube.
- Marcado como visto: automático al terminar un episodio en el sitio, y manual
  (marcar y desmarcar) para lo visto fuera del sitio.
- Posición de reproducción guardada por episodio para retomarla.
- Ordenar (por fecha de publicación en ambos sentidos, por duración) y filtrar
  (por podcast, ocultar vistos).
- Cola aleatoria que mezcla episodios de los podcasts elegidos y salta los vistos.
- Estado (vistos y posiciones) sincronizado entre varios dispositivos de un
  único usuario.

### No incluye
- Leer o sincronizar el historial de reproducción de YouTube (la API pública no
  lo da).
- Escuchar en segundo plano o con la pantalla bloqueada en el móvil.
- Varios usuarios, registro o cuentas públicas.
- Añadir o quitar podcasts desde la interfaz.
- Contenido que no esté en YouTube, como los episodios exclusivos de Podimo o
  los de Spotify.
- Descargas, avisos de nuevos episodios, recomendaciones o estadísticas de
  consumo visibles.
- Aplicación nativa.

## Hipótesis
| ID | Hipótesis | Métrica | Umbral | Resultado |
| --- | --- | --- | --- | --- |
| H1 | Creemos que, con los 3 podcasts reunidos en un solo sitio, los veré desde aquí y no desde YouTube. | Episodios con reproducción iniciada en el sitio por semana (registro de reproducciones). | ≥ 3 por semana durante las 4 semanas siguientes al lanzamiento. | Pendiente |
| H2 | Creemos que guardar la posición me hará terminar más episodios. | % de episodios empezados en el sitio que acaban marcados como vistos (registro de reproducciones y marcas). | ≥ 70 % en las 4 semanas siguientes al lanzamiento. | Pendiente |
| H3 | Creemos que el sitio será el sitio principal donde veo estos podcasts, así que marcar a mano será la excepción. | % de marcas de visto hechas a mano sobre el total de marcas (registro de marcas con su origen). | ≤ 30 % en las 4 semanas siguientes al lanzamiento. Por encima, el marcado automático no basta y hay que replantearlo. | Pendiente |
| H4 | Creemos que la cola aleatoria con varios podcasts es una forma de ver que de verdad usaré, no solo un extra. | % de reproducciones iniciadas desde la cola aleatoria frente a las iniciadas desde la lista ordenada (registro con su origen). | ≥ 40 % en las 4 semanas siguientes al lanzamiento. | Pendiente |

Requisito para las specs: ninguna métrica existe todavía. El sistema tiene que
registrar los eventos de reproducción (episodio, fecha, origen: cola aleatoria
o lista) y las marcas de visto (episodio, fecha, origen: automático o manual).

## Riesgos
- **Identificar los episodios.** El canal de Podimo publica muchos programas y
  "Permítame ser franco" puede publicar más que "Tengo miedo". Hay que seguir
  una lista de reproducción o un filtro, no el canal entero. Mitigación: antes
  de la spec del catálogo, comprobar qué lista o criterio identifica cada podcast.
- **Episodios que no están en YouTube (riesgo bajo).** Podimo podría reservar
  contenido para sus suscriptores. Según el humano, la primera y única
  temporada de "Tú de Ciencias y yo de Letras" está completa en YouTube; lo
  está confirmando. Mitigación: el MVP solo incluye lo publicado en YouTube.
- **Límites de la API de YouTube.** La YouTube Data API v3 necesita una clave y
  tiene cuota diaria. El RSS de un canal solo trae los últimos episodios.
  Mitigación: importar el historial una vez y después actualizar de forma
  incremental. La fuente la decide implementación, posiblemente con un ADR.
- **Vídeos que no se dejan integrar.** Un vídeo puede tener desactivada la
  reproducción integrada. Mitigación: enlazar a YouTube y permitir marcarlo a mano.
- **Lo visto fuera del sitio.** Lo que vea en la tele o en la app no se marca
  solo. Mitigación: marcado manual rápido; H3 mide si es suficiente.
- **Sincronizar entre dispositivos.** Exige guardar el estado en un servidor y
  proteger el acceso aunque haya un solo usuario. Mitigación: decisión de
  arquitectura (ADR) en la primera planificación.

## Preguntas abiertas
- ¿Qué lista de reproducción o criterio identifica cada podcast dentro de su
  canal? (Para "Tú de Ciencias y yo de Letras", el humano confirma si Podimo
  guarda contenido fuera de YouTube.)
- ¿Cuándo cuenta un episodio como visto al terminarlo en el sitio: al llegar al
  final o al pasar de un porcentaje (por ejemplo, el 90 %)?
- ¿Cómo se protege el acceso al sitio para que solo lo use su dueño?
- ¿La cola aleatoria mezcla todos los podcasts o deja elegir cuáles entran?
