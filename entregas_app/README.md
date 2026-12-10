# entregas_app

App Flutter de los retos de clase, cliente de la plataforma de entregas. Con `microservicios-entregas/` el gateway queda en el puerto 8080 (el valor por defecto de la app); con el `docker-compose.yml` de la raíz queda en el 8000.

## Correr

```bash
flutter pub get
flutter run -d chrome --dart-define=URL_BASE=http://127.0.0.1:8080
```

En el emulador de Android, `URL_BASE` es `http://10.0.2.2:8080`. En un celular físico es la IP de la computadora en la misma red.

## Pruebas

```bash
flutter test
```
