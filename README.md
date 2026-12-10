# Tópicos Web y Móvil - repositorio del equipo

[![Mascotas (Proyecto 3)](https://github.com/Cesaredmyt/proyectoEntregaTopicos/actions/workflows/mascotas-proyecto3.yml/badge.svg)](https://github.com/Cesaredmyt/proyectoEntregaTopicos/actions/workflows/mascotas-proyecto3.yml)

Integrantes: Cesar Enrique Díaz Maldonado, Enrique Martinez, Adrián Martínez Ortiz, José Antonio Medina Ayala y Paulo Cesar Perez Martinez.

Este repositorio tiene el **Proyecto 3 del equipo** y, aparte, los retos y actividades que se hicieron en clase.

## Proyecto 3: Mascotas / veterinaria

Sistema de una veterinaria que se usa desde la misma app de Flutter en navegador y en Android:

- **Catálogo** de productos con búsqueda.
- **Atención:** el dueño describe a su mascota (especie, edad, síntoma, horas, si come y toma agua, etc.) y el sistema recomienda el nivel de atención: leve, normal, prioritaria o urgente. Lo decide un modelo entrenado (árbol, random forest o red neuronal) y unas reglas de seguridad que solo pueden subir el nivel.
- **Solicitudes con folio** que se guardan en PostgreSQL y se consultan después.
- **Asistente de chat** que entiende la intención de la pregunta y contesta con datos reales (folios, catálogo y documentos de la clínica). No decide urgencias: para eso manda a Atención.

```
Flutter (web y Android) ──► gateway nginx :8080 ──► pedidos (Django + PostgreSQL)
                                               ├──► recomendar (Flask: modelos .joblib + reglas)
                                               └──► asistente (Flask: intenciones + documentos)
```

Cada servicio corre en su propio contenedor. Si `recomendar` se cae, la solicitud no se pierde: se guarda como `urgente` con su folio (plan B) y el resto de la app sigue funcionando.

Todo el detalle está en [`proyecto3-mascotas/README.md`](proyecto3-mascotas/README.md). Los documentos:

| Documento | Qué tiene |
|---|---|
| [`docs/arquitectura.md`](proyecto3-mascotas/docs/arquitectura.md) | Diagrama y reglas de la arquitectura |
| [`docs/analisis_patrones.md`](proyecto3-mascotas/docs/analisis_patrones.md) | Patrones de servidor, cliente, web y móvil, con el archivo donde está cada uno |
| [`docs/auditoria_ia.md`](proyecto3-mascotas/docs/auditoria_ia.md) | Auditoría del proyecto con dos IAs, verificada en el código |
| [`docs/informes-individuales/`](proyecto3-mascotas/docs/informes-individuales) | Informe de cada integrante |
| [`docs/capturas/`](proyecto3-mascotas/docs/capturas) y [`docs/video/MascotasProyecto.mp4`](proyecto3-mascotas/docs/video/MascotasProyecto.mp4) | Capturas de la app y video de respaldo de la demo |

## Correr el Proyecto 3

Requisitos: Docker Desktop y Flutter.

```bash
cd proyecto3-mascotas/backend
docker compose up -d --build
# gateway en http://127.0.0.1:8080 (salud: /salud/pedidos, /salud/recomendar, /salud/asistente)

cd ../app
flutter pub get
flutter run -d chrome --dart-define=URL_BASE=http://127.0.0.1:8080
```

En Android, `URL_BASE` cambia según dónde corre la app:

| Dónde | `URL_BASE` |
|---|---|
| Navegador en la misma compu | `http://127.0.0.1:8080` |
| Emulador de Android | `http://10.0.2.2:8080` |
| Celular físico (misma red wifi) | `http://<IP de la compu>:8080` |

```bash
flutter build apk --release --dart-define=URL_BASE=http://192.168.1.50:8080
```

Para ver el plan B: `docker compose stop recomendar`, registrar una solicitud en la app y revisar que quede `urgente` con folio. Después, `docker compose start recomendar`.

## Pruebas y GitHub Actions

```bash
cd proyecto3-mascotas/backend/recomendar && python -m unittest -v   # reglas de seguridad
cd proyecto3-mascotas/app && flutter test                           # lectura del JSON en la app
```

El workflow [`.github/workflows/mascotas-proyecto3.yml`](.github/workflows/mascotas-proyecto3.yml) corre en cada cambio del proyecto:

1. Las pruebas de las reglas.
2. Levanta el backend con Docker y prueba salud, catálogo, recomendación, folio y asistente.
3. Apaga `recomendar` y comprueba el plan B.
4. `flutter analyze`, `flutter test` y la construcción de la web y el apk.

Al subir un tag `v*`, publica el apk en [Releases](https://github.com/Cesaredmyt/proyectoEntregaTopicos/releases). Ese apk está construido para el emulador; para un celular físico se construye con la IP de la compu, como arriba.

## Retos y actividades de clase

| Carpeta | Qué es |
|---|---|
| `plataforma/`, `entregas/`, `nginx/`, `docker-compose.yml`, `manage.py` | Plataforma de entregas de los retos (Django). Se corre con `docker compose up -d --build` en la raíz (puerto 8000) o con `python manage.py runserver`. |
| `entregas_app/` | App Flutter cliente de la plataforma de entregas (ver su README). |
| `microservicios-entregas/` | La plataforma de entregas partida en microservicios. |
| `dataset-medios/` | Dataset y árbol de decisión de medios de entrega. |
| `actividades/` | Actividades individuales y de equipo. |
| `evidencias/`, `EXTRA.md` | Capturas y evidencias de los retos. |
