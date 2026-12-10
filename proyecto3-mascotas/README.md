# Mascotas / veterinaria — Proyecto 3 (integración, web y móvil)

[![Mascotas (Proyecto 3)](https://github.com/Cesaredmyt/proyectoEntregaTopicos/actions/workflows/mascotas-proyecto3.yml/badge.svg)](https://github.com/Cesaredmyt/proyectoEntregaTopicos/actions/workflows/mascotas-proyecto3.yml)

Tópicos Selectos de Tecnologías Web y Móvil. Equipo:

- Cesar Enrique Díaz Maldonado
- José Antonio Medina Ayala
- Enrique Martínez
- Paulo César Pérez Martínez
- Adrián Martínez Ortiz

Sistema integrado de una veterinaria. Reúne el catálogo, el recomendador del nivel de atención de una mascota (leve, normal, prioritaria o urgente), las solicitudes con folio y un asistente de chat para el comprador, todo desde una misma app de Flutter en navegador y en Android. Es una orientación, no un diagnóstico.

Qué incluye: catálogo y búsqueda, recomendación, solicitud con consulta por folio, asistente, app web y móvil, y GitHub Actions. Los informes están en `docs/`: la arquitectura, el análisis de patrones del equipo y, en `docs/informes-individuales/`, el informe de cada integrante (un archivo por persona, con el nombre `Apellidos_Nombre.md`).

```
Flutter ──► gateway (nginx :8080) ──► pedidos (Django): catálogo y solicitudes con folio
                                  ├─► recomendar (Flask): modelos .joblib + reglas
                                  └─► asistente (Flask): intención + documentos de la clínica
```

## Correr con Docker

```
cd backend
docker compose up -d --build
```

Usa PostgreSQL y carga los 12 productos de prueba.

## App Flutter

```
cd app
flutter pub get
flutter run -d chrome
```

La URL del servidor se cambia con `--dart-define=URL_BASE=...` (en emulador Android, `http://10.0.2.2:8080`).

Para que la sirva el gateway en http://127.0.0.1:8080:

```
flutter build web
cd ../backend
docker compose restart gateway
```

## APK

```
cd app
flutter build apk --release --dart-define=URL_BASE=http://10.0.2.2:8080
```

Queda en `app/build/app/outputs/flutter-apk/app-release.apk`. `10.0.2.2` es para el emulador; en un celular se pone la IP de la computadora en el WiFi.

## Django sin Docker (SQLite)

```
cd backend/pedidos
pip install -r requirements.txt
python manage.py migrate
python manage.py loaddata productos.json
python manage.py runserver
```

## Regenerar los modelos

```
cd backend/dataset-urgencia
pip install -r ../recomendar/requirements.txt
python generar_dataset.py
python entrenar_arbol.py
python entrenar_modelos.py
python comparar_algoritmos.py
```

Después se copian los tres `.joblib` a `backend/recomendar/modelo/`.

## Rutas

| Método y ruta | Qué hace |
| --- | --- |
| `GET /mascotas/productos/?q=` | Catálogo y búsqueda por nombre |
| `GET /mascotas/productos/<id>/` | Detalle |
| `POST /mascotas/recomendar/` | Recomendación, sin guardar |
| `POST /mascotas/pedidos/` | Recomienda, guarda y da el folio |
| `GET /mascotas/pedidos/` | Lista las 50 solicitudes más recientes |
| `GET /mascotas/pedidos/<folio>/` | Consulta por folio |
| `POST /mascotas/asistente/` | Pregunta al asistente: `{"mensaje": "..."}` |

El análisis de patrones está en `docs/analisis_patrones.md`.

## Asistente (Proyecto 2)

Un clasificador de intención (TF-IDF + regresión logística) decide qué se pregunta. Según el caso, el asistente consulta el servicio de pedidos (folio y catálogo), revisa que el recomendador esté disponible o busca el trozo más parecido en `backend/asistente/corpus/`. No genera texto: contesta con lo que encontró y dice de dónde salió. Tampoco decide urgencias: el recomendador necesita 8 datos que una frase no trae, y adivinarlos sería inventar la decisión. Por eso manda a la sección Atención.

El corpus se corta por título (trozos de unas 100 palabras). Cada trozo se puntúa por su oración más parecida y se usan hasta 3; el segundo y el tercero solo si se parecen casi tanto como el primero.

Los horarios, el teléfono y la política de citas del corpus son datos de ejemplo.

En la prueba, el clasificador acierta 75.9 % (29 frases que no vio; es una muestra chica).

Para reentrenar el clasificador:

```
cd backend/dataset-asistente
pip install -r ../asistente/requirements.txt
python entrenar_asistente.py
```

Después se copia el `.joblib` a `backend/asistente/modelo/`. El índice de los documentos se arma solo al construir la imagen (`python indexar.py`).

## Proyecto 3: integración

Base del equipo: catálogo y búsqueda, recomendación, solicitud con folio y consulta, y asistente. Todo se usa desde la misma app de Flutter, en navegador y en Android. El diagrama está en `docs/arquitectura.md` y el análisis de patrones (servidor, cliente, web y móvil) en `docs/analisis_patrones.md`.

URL base de la app según dónde corre (se pasa al compilar con `--dart-define=URL_BASE=...`):

| Dónde | URL base |
| --- | --- |
| Chrome o la web que sirve el gateway | `http://127.0.0.1:8080` (por defecto) |
| Emulador de Android | `http://10.0.2.2:8080` |
| Celular físico | `http://IP-de-la-PC:8080` (en el mismo WiFi) |

Si se apaga un servicio, el gateway sigue y solo falla su parte: sin `recomendar`, la solicitud se guarda como `urgente` con el plan B; sin `pedidos`, falla el catálogo y los folios. Con `docker compose stop recomendar` se ve en la app (botón Servicios).

Para sacar una versión: `git tag v1.0.0` y `git push origin v1.0.0`. Actions construye el apk y lo deja en **Releases**.

## GitHub Actions

El archivo `.github/workflows/mascotas-proyecto3.yml` (en la raíz del repo) levanta el backend y lo prueba, y construye la web y el apk. Corre al subir cambios, al subir un tag `v*` o a mano desde la pestaña **Actions → Run workflow**; la web y el apk se descargan de ahí.

Lo que revisa:

- Pruebas de las reglas de seguridad (`backend/recomendar/test_reglas.py`).
- Salud de los tres servicios, catálogo, recomendación, folio y asistente.
- Plan B: apaga `recomendar`, registra una solicitud y revisa que quede `urgente`, con folio y `plan_b: true`. Luego lo vuelve a encender.
- `flutter analyze` y `flutter test` (`app/test/modelos_test.dart`), y la construcción de la web y el apk.

Para correr las pruebas en local:

```bash
cd backend/recomendar && python -m unittest -v
cd app && flutter test
```

## Auditoría

Última auditoría: con Claude Opus 5.5 y Claude Sonnet 5.5; 9 hallazgos confirmados en el código (2 parciales) y 3 falsos positivos. Detalle en [`docs/auditoria_ia.md`](docs/auditoria_ia.md).

## Capturas

Caso: perro con picazón desde hace 30 horas, sin comer ni tomar agua.

**1. Entradas y recomendación**

![Entradas y recomendación](docs/capturas/1-entradas-y-recomendacion.jpg)

**2. Las reglas corrigen al modelo**

![Reglas](docs/capturas/2-reglas.jpg)

**3. Registro con folio**

![Registro](docs/capturas/3-registro-con-folio.jpg)

**4. Consulta por folio**

![Consulta](docs/capturas/4-consulta-por-folio.jpg)

## Capturas del asistente

**Saludo**

![Saludo](docs/capturas/5-asistente-saludo.jpg)

**Consulta de un folio (servicio de pedidos)**

![Consulta de un folio (servicio de pedidos)](docs/capturas/6-asistente-folio.jpg)

**Pregunta de la clínica (documentos)**

![Pregunta de la clínica (documentos)](docs/capturas/7-asistente-documentos.jpg)

**Pregunta fuera del tema**

![Pregunta fuera del tema](docs/capturas/8-asistente-fuera-de-tema.jpg)

**Pregunta de urgencia: manda al recomendador**

![Pregunta de urgencia: manda al recomendador](docs/capturas/9-asistente-urgencia.jpg)

## Capturas en Android físico

App instalada en un celular real, con la computadora conectada al hotspot del celular y el apk construido con `--dart-define=URL_BASE=http://<IP de la computadora>:8080`.

| | |
|---|---|
| ![Formulario de atención](docs/capturas/android/1-atencion-formulario.jpg) | ![Recomendación corregida por reglas](docs/capturas/android/2-recomendacion.jpg) |
| **1. Formulario de atención** | **2. Recomendación:** el modelo dice normal y la regla de 24 horas la sube a prioritaria |
| ![Asistente](docs/capturas/android/3-asistente.jpg) | ![Catálogo](docs/capturas/android/6-catalogo.jpg) |
| **3. Asistente:** responde con el documento de horarios | **4. Catálogo:** búsqueda de "arena" |
| ![Servicio caído](docs/capturas/android/4-servicio-caido.jpg) | ![Plan B](docs/capturas/android/5-plan-b.jpg) |
| **5. Recomendar apagado:** el gateway sigue vivo y avisa que ese servicio no responde | **6. Plan B:** la solicitud se registra como urgente, con folio |
