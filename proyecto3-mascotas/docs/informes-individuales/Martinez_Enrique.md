# Proyecto 3 — Informe individual

Enrique Martínez — 22121275

Tema: Mascotas / veterinaria.

## Qué aporté

Probé el backend en mi computadora con Docker Compose, mandando las peticiones por el gateway:

- El catálogo y el registro de solicitudes con folio funcionaron.
- En un perro con picazón que no comía ni tomaba agua desde hacía 30 horas, los tres modelos decían `normal` y las reglas lo subieron a `prioritaria`.
- El asistente respondió el horario de la clínica y, al preguntarle por una urgencia, mandó a la sección Atención.
- Al mandar una solicitud incompleta, no se guardó y la respuesta dijo qué campos faltaban.
- Ante una pregunta fuera del tema, el asistente dijo que no tenía información en vez de inventar una respuesta.
- Con `recomendar` apagado, el catálogo siguió funcionando y la solicitud se guardó como `urgente` (plan B).

## Decisiones

- **Microservicios con gateway.** Si un servicio se cae, los demás siguen.
- **Las reglas solo suben el nivel.** El modelo puede equivocarse aunque tenga mucha confianza.
- **El asistente no decide urgencias.** Con una sola frase no hay datos suficientes, así que manda al formulario.

## Qué aprendí

Separar servicios tiene un costo: lo que antes era un `import` ahora es una llamada por red que puede fallar. Por eso hace falta un plan B, y conviene probarlo apagando un servicio.
