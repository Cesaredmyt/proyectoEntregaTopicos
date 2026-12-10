# Auditoría del proyecto con IA

Responsable: José Antonio Medina Ayala

## Herramientas y método

- IA A: Claude Opus 5.5. Revisó el repositorio completo y corrió búsquedas sobre el código.
- IA B: Claude Sonnet 5.5, como segunda opinión. Solo recibió un paquete de contexto sin secretos: árbol de archivos, tabla de endpoints, `nginx.conf`, `views.py`, `cliente_recomendar.py`, `recomendar/app.py`, `reglas.py`, `api_mascotas.dart` y `docker-compose.yml`.
- A las dos se les pidió lo mismo: hallazgos numerados con severidad, archivo, evidencia, riesgo y una comprobación de 5 minutos, separando hechos de hipótesis.
- Cada hallazgo se verificó a mano en el código antes de aceptarlo.

## Tabla de hallazgos

| # | Hallazgo | IA A | IA B | ¿Lo vimos en el código? | Qué hicimos |
|---|---|---|---|---|---|
| 1 | CI no prueba el plan B (apagar `recomendar`) | Media | No lo vio | Sí: el workflow no tenía ningún paso que detuviera `recomendar` | Paso nuevo en el job `backend`: apaga `recomendar`, espera 503 con `urgente`, folio y `plan_b: true`, y lo vuelve a encender |
| 2 | No hay pruebas automáticas (`app/test` no existe) | Media | No lo vio | Sí | `backend/recomendar/test_reglas.py` (10 pruebas) y `app/test/modelos_test.dart` (6 pruebas), las dos en CI |
| 3 | No hay tag ni Release, aunque el README describe `v1.0.0` | Baja | No lo vio | Sí: `git tag` vacío, el job `publicar` nunca corrió | Se acuerda con el equipo subir `v1.0.0` |
| 4 | La raíz del repo no tiene README y mezcla el ejemplo de clase y actividades | Media | No lo vio (solo recibió la subcarpeta) | Sí | README en la raíz con qué es cada carpeta y cómo correr el Proyecto 3 |
| 5 | Credenciales en `docker-compose.yml` | Baja | Alta | Parcial: son valores de desarrollo (`cambiar-en-produccion`, `mascotas`); `settings.py` lee la clave de una variable de entorno | Se dejan; en producción irían en un `.env` ignorado |
| 6 | Falta `productos.json`, `migrar` fallaría | No | Alta | **No.** Existe en `backend/pedidos/mascotas/fixtures/productos.json` | Nada (falso positivo) |
| 7 | Faltan los `.joblib`, todo caería en plan B | No | Alta | **No.** Están los tres de `recomendar/modelo/` y `asistente/modelo/modelo_asistente.joblib`; el índice se genera con `RUN python indexar.py` | Nada (falso positivo) |
| 8 | URL base `127.0.0.1` y HTTP bloqueado en Android | Baja | Media | Parcial: `URL_BASE` se pasa con `--dart-define`, y el manifest ya tiene `INTERNET` y `usesCleartextTraffic="true"` | Nada en código; el README ya documenta la IP de la PC |
| 9 | CORS `*` y `GET /mascotas/pedidos/` sin autenticación | Baja | Media | Sí | Se acepta para la demo; queda como pendiente si el sistema saliera a producción |
| 10 | Comentario copiado de otro proyecto ("la camioneta…") | No lo vio | Baja | Sí: `views.py` línea 12 | Comentario reescrito con el dominio de mascotas |
| 11 | La regla de 24 h usa `>` en un caso y `>=` en otro | No lo vio | Baja | Sí: `reglas.py` líneas 22 y 30. Con 24 horas exactas sin comer ni beber, un perro quedaba fuera de la regla | Las dos reglas usan `>= 24` ("24 horas o más"): como solo suben el nivel, el caso límite se incluye. Se ajustó el texto en el corpus del asistente y en `analisis_patrones.md`, y hay una prueba para las 24 horas exactas |
| 12 | No hay servidor de producción, solo `app.run` | No | Hipótesis | **No.** Los tres Dockerfile usan `gunicorn` | Nada (falso positivo) |

Resultado: 9 hallazgos confirmados (2 de ellos parciales) y 3 falsos positivos.

## Falsos positivos

1. **Fixture faltante (hallazgo 6).** IA B dedujo que no existía porque no venía en el árbol que le dimos. El archivo está en `backend/pedidos/mascotas/fixtures/productos.json` y `migrar` lo carga.
2. **Modelos faltantes (hallazgo 7).** Pasó lo mismo: el árbol del paquete no incluía la carpeta `modelo/`. Los `.joblib` están versionados y `/salud/recomendar` los lista.
3. **Sin gunicorn (hallazgo 12).** IA B vio `app.run` en `app.py` y supuso que así arrancaba. Los Dockerfile usan `gunicorn` con 2 workers.

Lo que aprendimos: la IA que solo ve un paquete parcial inventa faltantes. Por eso cada hallazgo se revisó en el código, y la severidad "alta" de IA B en secretos bajó a "baja" al ver que son valores de desarrollo.

## Cambios hechos

| Archivo | Cambio | Commit |
|---|---|---|
| `.github/workflows/mascotas-proyecto3.yml` | Pruebas de reglas, prueba del plan B y `flutter test` | |
| `backend/recomendar/test_reglas.py` | 10 pruebas de las reglas de seguridad | |
| `app/test/modelos_test.dart` | 6 pruebas de lectura del JSON (incluye la respuesta del plan B) | |
| `README.md` (raíz) y `entregas_app/README.md` | Qué hay en cada carpeta y cómo correrlo | |
| `backend/pedidos/mascotas/views.py` | Comentario del plan B reescrito | |
| `backend/recomendar/reglas.py`, `backend/asistente/corpus/guia_cuidados.md`, `docs/analisis_patrones.md` | Regla de 24 horas sin comer ni beber con `>= 24` | |
| `README.md` del proyecto | Qué revisa Actions, cómo correr las pruebas y línea de última auditoría | |

## Pendientes

- Subir el tag `v1.0.0` para que Actions publique el apk en Releases.
- CORS abierto y listado de solicitudes sin autenticación (aceptado para la demo).
