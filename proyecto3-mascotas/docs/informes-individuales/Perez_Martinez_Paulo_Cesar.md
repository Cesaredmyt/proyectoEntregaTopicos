# Proyecto 3 — Informe individual

Paulo César Pérez Martínez — 22121268

Tema: Mascotas / veterinaria.

## Qué aporté

Revisé la documentación y el análisis de patrones contra el código, para que lo que dicen los informes sí esté en el repo:

- Cada patrón de la tabla del servidor está en el archivo que se indica: Strategy en `reglas.py` y `recomendador.py`, Adapter en `cliente_recomendar.py` y en `clasificar` del asistente, Facade en `crear_pedido`, Repository en `repositorio.py` y Gateway en `nginx.conf`.
- Las reglas de la arquitectura se cumplen: Flutter solo conoce la dirección del gateway, solo `pedidos` toca la base y el asistente no decide urgencias, solo manda a Atención.
- Los clientes entre servicios (`cliente_recomendar.py` y `clientes.py` del asistente) tienen tiempo de espera, que es lo que permite el plan B cuando `recomendar` no responde.
- El gateway pone los encabezados CORS que necesita la web, y en Android están el permiso de red y el tráfico `http`.
- La única diferencia que encontré: el README y `arquitectura.md` decían que el workflow era `.github/workflows/mascotas.yml`, pero el archivo se llama `mascotas-proyecto3.yml`. Ya lo corregí en los dos documentos.

## Decisiones

- **Microservicios con gateway.** Una sola puerta para web y móvil; por eso no hizo falta un BFF por cliente.
- **Patrones solo donde resuelven algo.** Strategy evita una cadena de `if` en las reglas; Observer se dejó fuera porque después de guardar una solicitud no pasa nada más.
- **El asistente y el recomendador separados.** Así solo una parte decide el nivel de atención.

## Qué aprendí

Un documento de arquitectura sirve si se puede comprobar en el código. Revisarlo archivo por archivo encuentra detalles, como un nombre de archivo que cambió, que al escribir el informe no se notan.

Nombrar un patrón no basta: hay que poder decir qué problema evita. En este proyecto cada patrón de la tabla tiene una respuesta a esa pregunta.
