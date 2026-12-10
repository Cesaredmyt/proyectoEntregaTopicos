# Tópicos Web y Móvil — repositorio del equipo

[![Mascotas (Proyecto 3)](https://github.com/Cesaredmyt/proyectoEntregaTopicos/actions/workflows/mascotas-proyecto3.yml/badge.svg)](https://github.com/Cesaredmyt/proyectoEntregaTopicos/actions/workflows/mascotas-proyecto3.yml)

Integrantes: Cesar Enrique Díaz Maldonado, Enrique Martinez, Adrián Martínez Ortiz, José Antonio Medina Ayala y Paulo Cesar Perez Martinez.

## Qué hay en cada carpeta

| Carpeta | Qué es |
|---|---|
| `proyecto3-mascotas/` | **Proyecto 3 del equipo** (veterinaria): gateway nginx, pedidos (Django + PostgreSQL), recomendar y asistente (Flask), y la app Flutter para web y Android. Su README tiene todos los pasos. |
| `plataforma/`, `entregas/`, `nginx/`, `docker-compose.yml`, `manage.py` | Plataforma de entregas de los retos de clase (Django). |
| `entregas_app/` | App Flutter de los retos de clase, cliente de la plataforma de entregas (ver su README). |
| `microservicios-entregas/` | Ejercicio de clase: la plataforma de entregas partida en microservicios. |
| `dataset-medios/` | Dataset y árbol de decisión de medios de entrega. |
| `actividades/` | Actividades individuales y de equipo. |
| `evidencias/`, `EXTRA.md` | Capturas y evidencias de los retos. |
| `.github/workflows/` | GitHub Actions del Proyecto 3. |

## Correr el Proyecto 3

```bash
cd proyecto3-mascotas/backend
docker compose up -d --build
# gateway en http://127.0.0.1:8080

cd ../app
flutter pub get
flutter run -d chrome --dart-define=URL_BASE=http://127.0.0.1:8080
```

En un celular físico, `URL_BASE` lleva la IP de la computadora en la misma red (por ejemplo `http://192.168.1.50:8080`). Los demás pasos (apk, plan B, rutas, capturas) están en [`proyecto3-mascotas/README.md`](proyecto3-mascotas/README.md).

## Pruebas

```bash
cd proyecto3-mascotas/backend/recomendar && python -m unittest -v   # reglas de seguridad
cd proyecto3-mascotas/app && flutter test                           # modelos de la app
```

GitHub Actions corre las dos, levanta el backend con Docker, prueba el plan B apagando `recomendar` y construye la web y el apk.

## Correr la plataforma de entregas (retos de clase)

```bash
docker compose up -d --build        # http://127.0.0.1:8000
# o sin Docker:
python manage.py migrate
python manage.py runserver
```
