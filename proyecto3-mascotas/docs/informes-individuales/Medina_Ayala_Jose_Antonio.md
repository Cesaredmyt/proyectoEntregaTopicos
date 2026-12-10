# Proyecto 3 - Informe individual

José Antonio Medina Ayala - 22121289

Tema: Mascotas / veterinaria.

## Qué aporté

Mi parte fue comprobar que el sistema hiciera lo que dice su documentación, corregir lo que no coincidía y dejar esa comprobación automatizada, para que no dependa de que alguien se acuerde de probar a mano antes de cada entrega.

### Auditoría del proyecto con IA

- Hice la auditoría que pide la página del curso (`docs/auditoria_ia.md`). La basé en la que hicimos en equipo para el Proyecto 1 con modelos locales en Ollama: mismo método, mismo prompt y mismo formato del paquete de contexto. Esta vez la hice sobre el Proyecto 3 con Claude Opus como revisor principal y Claude Sonnet como segunda opinión. Usé estos modelos porque tengo acceso pagado a ellos.
- La ventaja frente a un modelo local con Ollama: en una computadora normal solo corren modelos pequeños, con poco contexto y sin conexión a herramientas. No les cabe el repositorio completo y pierden el hilo entre archivos. Con Opus pude revisar el repositorio entero, buscar en el código y cruzar archivos, por ejemplo, comparar lo que promete el README con lo que de verdad hace el workflow.
- Armé el paquete de contexto sin secretos que pide la página: dominio, arquitectura, tabla de endpoints, árbol de archivos y el código de los archivos clave (gateway, vistas de pedidos, cliente del recomendador, servicio recomendar, reglas, cliente de Flutter y Docker Compose). No incluí datasets, modelos entrenados, base de datos ni historial de Git.
- A los dos modelos les pedí lo mismo: hallazgos numerados con severidad, archivo, evidencia, riesgo y una comprobación de cinco minutos, separando hechos de suposiciones.
- Revisé cada hallazgo en el código. Quedaron 9 confirmados y 3 falsos positivos. Los falsos positivos salieron de la IA que solo vio una parte del proyecto: aseguró que faltaban los modelos entrenados, los productos de prueba y el servidor de producción, y los tres existen.

### Reglas de seguridad corregidas

- Revisé las seis reglas que suben el nivel de atención, comparando sus límites entre sí. Las dos reglas de 24 horas no coincidían: la de "sin comer ni beber" pedía más de 24 horas y la de "gato sin comer" pedía 24 o más. Un perro con exactamente 24 horas sin comer ni tomar agua se quedaba en `normal`.
- Alineé las dos con el mismo criterio, "24 horas o más". También actualicé la razón que ve el usuario, el documento de la clínica que consulta el asistente y el análisis de patrones, para que el sistema diga lo mismo en todas partes.
- Lo comprobé por el gateway con los tres modelos: con 24 horas el caso sale `prioritaria` y con 23 sale `normal`.

### Pruebas automáticas

El proyecto no tenía pruebas. Agregué dos grupos:

- **Pruebas de las reglas de seguridad (Python).** Revisan que cada regla se active en su caso y no antes de su límite, que un caso sano quede en el nivel más bajo, que cuando aplican varias reglas gane la más alta y que ninguna pueda bajar el nivel. Corren en segundos, sin Docker y sin cargar el modelo.
- **Pruebas de la app (Flutter).** Revisan que la app lea bien cada respuesta del servidor: productos, recomendación, solicitudes con folio, respuestas del asistente y la respuesta del plan B, que llega incompleta. Si el servidor cambia un campo, la prueba falla antes de que la app falle en un celular.

### GitHub Actions, release y documentación

- Agregué al workflow las dos pruebas y una prueba del plan B. Apaga el servicio de recomendación, registra una solicitud, comprueba que quede guardada como urgente con su folio y vuelve a encender el servicio. Antes el plan B solo estaba descrito; ahora se demuestra en cada cambio.
- Publiqué la versión v1.0.0: Actions construyó el apk y lo dejó en Releases, para descargarlo desde GitHub en vez de pasarlo por chat.
- Escribí el README de la raíz del repositorio: qué hay en cada carpeta, cómo levantar el proyecto, qué dirección usar según el dispositivo (navegador, emulador o celular) y cómo correr las pruebas.

### Prueba en un Android físico

- Probé la app en mi celular, fuera del emulador, que es la prueba que más se parece a como la usaría un dueño de mascota. Conecté la computadora al hotspot del celular, construí el apk con la IP de la computadora en esa red y abrí en el firewall de Windows el puerto 8080 del gateway.
- En el celular recorrí el flujo completo: catálogo, recomendación del nivel de atención, registro y consulta por folio, asistente y plan B con `recomendar` apagado.
- Para qué sirve: el emulador y el navegador esconden problemas que solo aparecen en un teléfono real, como la IP de la computadora, el firewall, el permiso de internet de Android o el tráfico `http` sin cifrar. Esta prueba demuestra que el mismo código de Flutter funciona en web y en Android, que es lo que pide el proyecto, y deja lista la forma de conectar el celular para la demo en vivo, sin depender del wifi de la escuela.

### Video de la demostración

- Participé en la generación del video del proyecto (`docs/video/MascotasProyecto.mp4`), que sirve de respaldo si la demo en vivo falla.

## Decisiones

- **Incluir el caso límite en las reglas.** Las reglas solo pueden subir el nivel. Si una regla se activa de más, la mascota se atiende antes de lo necesario; si se activa de menos, una mascota en riesgo puede quedarse esperando. Los dos errores no cuestan lo mismo, así que el límite se incluye.
- **Un mismo criterio en todas partes.** El criterio de las 24 horas aparece en las reglas, en la razón que ve el usuario, en el documento que usa el asistente y en el análisis. Si cada lugar dice algo distinto, el usuario recibe respuestas que se contradicen, por eso los cambié juntos.
- **Probar las reglas separadas del modelo.** Las reglas son lo que garantiza la seguridad y no dependen de scikit-learn. Probarlas solas hace las pruebas rápidas y, si una falla, se sabe que el problema está en las reglas y no en el modelo.
- **En Flutter, probar la lectura de los datos y no las pantallas.** La lectura del JSON es lo que se rompe cuando cambia el servidor. Estas pruebas no se vuelven frágiles cada vez que cambia el diseño.
- **Probar el plan B apagando el servicio de verdad.** Simularlo en código no demuestra que el gateway, los tiempos de espera y la base de datos funcionen bien juntos; apagar el contenedor sí lo demuestra.
- **Dos IAs y verificación humana.** Una sola IA puede equivocarse con mucha seguridad. La segunda opinión sirve para encontrar desacuerdos, y el código decide. Ningún hallazgo entró a la tabla sin decir dónde se comprobó.

## Qué aprendí

Una IA que solo ve parte del proyecto inventa faltantes con mucha seguridad. Sus hallazgos sirven como lista de cosas por revisar, no como resultado. Comparado con la auditoría del Proyecto 1 con modelos locales, donde ningún hallazgo de las IAs fue un error real, aquí sí salieron errores reales, pero igual hubo que comprobar cada uno.

Un error de seguridad puede esconderse en un solo carácter: `>` en lugar de `>=`. Revisar las reglas una por una no lo muestra; compararlas entre sí y probar justo el valor límite, sí.

El plan B no está demostrado hasta que una prueba apaga el servicio y revisa lo que pasa. Escribirlo en el README no basta.
