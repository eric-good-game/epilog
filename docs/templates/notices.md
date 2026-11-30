# Avisos: [feature]

Avisos persistentes entre roles para un slice. Producto escribe en
`docs/product/notices/<feature>.md`; Implementación, en
`docs/work/notices/<feature>.md`. Cada rol solo edita su archivo; quien recibe
el aviso lo aplica en sus propios documentos, con aprobación del humano.

Numeración: los avisos de Producto empiezan por `P-` (P-01, P-02...) y los de
Implementación por `I-` (I-01, I-02...).

## P-01: [Título] (o I-01 en el archivo de Implementación)
- Fecha: YYYY-MM-DD
- Para: Implementación / Producto
- Origen: [commit, archivo, ADR o conversación con el humano]
- Decidido por el humano: [solo lo que el humano decidió; "nada" si es una propuesta]
- Propuesto: [detalles que propone quien avisa, pendientes de confirmar]
- Qué hay que cambiar: [archivo y cambio esperado]
- Estado: Abierto / Aplicado en [commit] / Descartado ([motivo])
