# Proyecto 3 — Informe de equipo: análisis de patrones, web y móvil

Tema: Mascotas / veterinaria.

Integrantes:

- Cesar Enrique Díaz Maldonado
- José Antonio Medina Ayala
- Enrique Martínez
- Paulo César Pérez Martínez
- Adrián Martínez Ortiz

## Arquitectura elegida

El equipo eligió **microservicios con gateway**, una de las dos líneas del enunciado. El diagrama está en `docs/arquitectura.md`.

| Pieza | Tecnología | Qué hace |
| --- | --- | --- |
| `gateway` | nginx | Única puerta de entrada; reparte las rutas y sirve la web de Flutter |
| `pedidos` | Django | Catálogo con búsqueda, solicitudes con folio y consulta por folio |
| `recomendar` | Flask, scikit-learn | Los modelos `.joblib` y las reglas de seguridad |
| `asistente` | Flask, scikit-learn | Clasifica la intención y responde con datos reales o con documentos de la clínica |
| `db` | PostgreSQL | Guarda productos y solicitudes |
| `app` | Flutter | El mismo código para web y Android |

Por qué no un monolito: si falla el modelo, el catálogo y el registro de solicitudes siguen funcionando (la solicitud se guarda como `urgente` con un aviso de plan B). El asistente se ubica detrás del gateway, sin romper el borde, y Flutter nunca llama a la dirección de un servicio interno. La base es PostgreSQL porque hay varios contenedores con Compose.

## Servidor: patrones del backend

| Patrón           | Archivo                                                                 | Qué evita                                                                               |
| ---------------- | ----------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| Strategy         | `recomendar/reglas.py` y `recomendador.py`                              | Una cadena de `if`: cada regla es una función y los tres modelos se pueden intercambiar |
| Adapter          | `recomendar/recomendador.py`, `pedidos/mascotas/cliente_recomendar.py` y `asistente/asistente.py` (`clasificar`) | Que el resto dependa del formato del modelo o del otro servicio |
| Facade           | `pedidos/mascotas/views.py` (`crear_pedido`)                            | Que la app tenga que hacer cuatro pasos: validar el caso, pedir el nivel, guardar y armar la respuesta |
| Repository       | `pedidos/mascotas/repositorio.py`                                       | Consultas a la base repetidas en las vistas                                             |
| Front Controller | `gateway/nginx.conf` y `pedidos/mascotas/urls.py`                       | Que cada parte revise las rutas por su cuenta                                           |
| Gateway          | `gateway/nginx.conf`                                                    | Que la app tenga que conocer la dirección de cada servicio                              |
| MVC              | `models.py`, `views.py` y el JSON de respuesta                          | Mezclar los datos con la lógica                                                         |

No se usó _Observer_ porque después de guardar una solicitud no pasa nada más. Tampoco _BFF_: la web y el móvil piden el mismo JSON, así que una sola puerta (el gateway) alcanza; un BFF por cliente solo repetiría rutas.

## Cliente: Flutter

| Patrón o decisión                | Archivo                                     | Qué evita                                              |
| -------------------------------- | ------------------------------------------- | ------------------------------------------------------ |
| Servicio aparte de las pantallas | `app/lib/servicios/api_mascotas.dart`       | Repetir la URL y el manejo de errores en cada pantalla |
| MVC (a grandes rasgos)           | `pantallas/`, `modelos/` y `servicios/`     | Mezclar lo que se ve con los datos                     |
| Composición de widgets           | `app/lib/widgets/`                          | Repetir el mismo campo en varios lados                 |
| Estado local con `setState`      | `pantallas/atencion.dart` y `catalogo.dart` | Usar un manejador de estado que la app no necesita     |
| Secciones que conservan estado   | `app/lib/main.dart`                         | Perder lo escrito al cambiar de sección                |

## Web y móvil: qué es igual y qué cambia

Es el mismo código de Flutter (`app/lib`) y la misma API; no hay una arquitectura distinta por plataforma.

| | Web | Móvil (Android) |
| --- | --- | --- |
| Código | `app/lib` | `app/lib` |
| Empaquetado | `flutter build web` → `app/build/web`, que sirve el gateway | `flutter build apk` → `app-release.apk` |
| URL base | `http://127.0.0.1:8080` (el valor por defecto; solo sirve en la misma computadora que el gateway, desde otra se compila con su IP) | `http://10.0.2.2:8080` en emulador; `http://IP-de-la-PC:8080` en un celular, con `--dart-define=URL_BASE=...` |
| Restricción propia | CORS: el navegador bloquea respuestas de otro origen, por eso el gateway pone los encabezados | Permiso `INTERNET` y `usesCleartextTraffic` en `AndroidManifest.xml`, porque el gateway usa `http` y no `https` |
| Cómo se actualiza | Se vuelve a construir y se recarga el navegador | Se instala de nuevo el apk (viene en el Release del tag) |

Lo único que cambia entre las dos builds es `URL_BASE` (se fija al compilar) y esas dos restricciones de la plataforma.

## Las dos IAs del sistema

**Recomendador (`recomendar/`).** Tres modelos entrenados (árbol, Random Forest y red neuronal) sobre un dataset del dominio; el Random Forest es el que se usa por defecto. Seis reglas de seguridad pueden subir el nivel, nunca bajarlo. Patrones: Strategy y Adapter.

**Asistente (`asistente/`).** Un clasificador de intención (TF-IDF y regresión logística) decide qué se pregunta. Según el caso consulta el servicio de pedidos (folio y catálogo), revisa que el recomendador esté disponible o busca el trozo más parecido en los documentos de la clínica. No genera texto y no decide urgencias: eso es del recomendador.

| Patrón o decisión                  | Archivo                                                                  | Qué evita                                                                                           |
| ---------------------------------- | ------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------- |
| Adapter                            | `asistente/asistente.py` (`clasificar`) y `app/lib/modelos/mensaje.dart` | Que el resto dependa del formato del modelo o del JSON: salen una intención y unas etiquetas claras |
| Cliente de los otros servicios     | `asistente/clientes.py`                                                  | Repetir direcciones, tiempo de espera y errores en cada consulta                                    |
| Modelo cargado en el servidor      | `asistente/app.py` y `asistente.py` (`obtener_modelo`)                   | Entrenar o cargar el `.joblib` en cada petición: se entrena aparte y se carga una vez               |
| Cliente y servidor separados       | `app/lib/servicios/api_mascotas.dart` y `asistente/app.py`               | Meter el modelo y los documentos dentro de la app                                                   |
| Estados del chat                   | `app/lib/pantallas/chat_asistente.dart`                                  | Mandar dos veces o dejar a la persona sin saber qué pasa: vacío, enviando, respuesta o error        |
| Recomendador y asistente separados | `recomendar/` y `asistente/`                                             | Que dos partes decidan la urgencia: el asistente solo remite al recomendador                        |

## Un caso donde las reglas corrigen al modelo

Perro de 36 meses, con picazón desde hace 30 horas y sin comer ni tomar agua. El modelo dice `normal` (82 %) porque la picazón casi no pesa, pero la regla de más de 24 horas sin comer ni beber lo sube a `prioritaria`. Las reglas solo pueden subir el nivel.

## Qué pasa si se apaga un servicio

| Servicio apagado | Qué se ve |
| --- | --- |
| `recomendar` | La solicitud se guarda como `urgente`, marcada como plan B; el catálogo y los folios siguen |
| `pedidos` | No hay catálogo ni folios; la recomendación y el chat de documentos siguen |
| `asistente` | Falla solo el chat |
| `db` | Fallan el catálogo y los folios (no hay plan B para la base) |

## El sistema frente al ejemplo de clase

El ejemplo recomienda un medio de transporte y este sistema el nivel de atención de una mascota. Allá las reglas descartan lo imposible y se toma el siguiente; aquí exigen un nivel mínimo, y la especie cambia dos casos: un gato sin comer ([fuente](https://www.petmd.com/cat/conditions/digestive/hepatic-lipidosis-cats-fatty-liver-disease)) y un cachorro de perro sin vacunas ([fuente](https://www.msdvetmanual.com/digestive-system/infectious-diseases-of-the-gastrointestinal-tract-in-small-animals/canine-parvovirus-infection-parvoviral-enteritis-in-dogs)). Es una orientación, no un diagnóstico.
