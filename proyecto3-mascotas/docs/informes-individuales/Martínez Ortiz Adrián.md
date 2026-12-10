# Proyecto 3 — Informe individual

Adrián Martínez Ortiz — 22121308

Asignatura: Tópicos Selectos de Tecnologías Web y Móvil. Tema del equipo: Mascotas / veterinaria.

## 1. Identificación y contribución en el equipo

**Dominio.** Mascotas / veterinaria: el sistema recomienda el nivel de atención de una mascota (`leve`, `normal`, `prioritaria` o `urgente`), registra solicitudes con folio y tiene un asistente de chat para el comprador. Es una orientación, no un diagnóstico.

**Mi aporte en el repositorio** (según `git log`):

| Commit | Qué es |
| --- | --- |
| `1661c0d`, `1526540` | Reto 1: dejé corriendo el proyecto de entregas en macOS (evidencia en `EXTRA.md` y `evidencias/reto1-adrian-estado.png`). |
| `c245f3a`, `96a16a3` | Actividad de arquitectura: `actividades/arquitectura/22121308_Martínez_Ortiz.md`. |

El equipo partió del proyecto de Mascotas de Cesar Díaz (lo indica su informe). Mi parte fue el análisis de arquitectura y la revisión del código integrado, que es lo que describe este informe.

**Cómo se relaciona mi aporte con lo que se construyó.**

- En la actividad de arquitectura clasifiqué la plataforma del Proyecto 1 como **monolito + API** y propuse extraer **solo el servicio de IA** (el modelo y sus librerías) y dejar el resto en un solo proyecto Django. Ese es el mismo corte que aparece en el Proyecto 3: `backend/recomendar/` es un servicio aparte que se llama por HTTP desde `backend/pedidos/mascotas/cliente_recomendar.py`, con un tiempo máximo de espera y un plan B si no responde. Las preguntas que planteé (qué pasa si el recomendador tarda, se cae o devuelve error) están resueltas en `views.py` (`_plan_b`).
- Una diferencia entre mi propuesta y la versión final: yo dejaba `reglas.py` en pedidos, porque cambia con el negocio y no con el modelo, y la usaba como plan B. En el Proyecto 3 las reglas viven dentro de `recomendar/reglas.py` y el plan B es otro: asignar `urgente` sin evaluar (`NIVEL_POR_DEFECTO` en `views.py`). Veo la razón en el código: si pedidos tuviera una copia de las reglas, habría dos copias de la regla de seguridad que pueden diverger.
- Para este informe leí y revisé los módulos que se describen abajo: `recomendar/`, `asistente/`, `pedidos/`, `gateway/nginx.conf`, `docker-compose.yml` y `app/lib/`. Todo lo que cito lo comprobé en el archivo indicado.

## 2. Los dos componentes de IA, sin mezclar responsabilidades

Hay dos IAs y cada una vive en su servicio. No se importan entre sí.

| | Recomendador | Asistente |
| --- | --- | --- |
| Servicio | `backend/recomendar/` (Flask, puerto 8002) | `backend/asistente/` (Flask, puerto 8003) |
| Archivos `.joblib` | `modelo/modelo_urgencia.joblib` (árbol), `modelo_bosque.joblib` (Random Forest, el de por defecto) y `modelo_red.joblib` (MLP) | `modelo/modelo_asistente.joblib` (TF-IDF + regresión logística) |
| Qué hace | Calcula el nivel de atención | Entiende qué pregunta la persona y la orienta |
| Reglas | `recomendar/reglas.py`: 6 funciones en la lista `REGLAS`, solo suben el nivel | No tiene. Solo el umbral `UMBRAL_CONFIANZA = 0.35` de su clasificador |
| Endpoint propio | `POST /sugerir`, `GET /salud` | `POST /preguntar`, `GET /salud` |
| Por el gateway | `POST /mascotas/recomendar/` | `POST /mascotas/asistente/` |
| Entrenamiento | `backend/dataset-urgencia/` (10 000 casos) | `backend/dataset-asistente/` (114 frases, 6 intenciones) |

### Cómo trabaja el recomendador

`RecomendadorSklearn.explicar()` en `recomendar/recomendador.py` hace tres cosas en orden: el modelo da probabilidades con `predict_proba` y se arma el ranking; `nivel_minimo(caso)` de `reglas.py` devuelve el nivel mínimo que exigen las reglas; y si el modelo prefirió un nivel menor, se queda el de las reglas (`corregido_por_reglas`). Las reglas están en un archivo aparte, sin dependencia de scikit-learn, y por eso `recomendar/test_reglas.py` corre sin Docker (corrí `python3 -m unittest`: 10 pruebas, todas pasan).

### Cómo trabaja el asistente

`responder()` en `asistente/asistente.py` clasifica la frase con `clasificar()` y, según la intención, hace una sola cosa:

- `rastreo_folio` y `buscar_producto`: pide datos vivos a **pedidos** con `Consultas` (`asistente/clientes.py`): `GET /mascotas/pedidos/<folio>/` y `GET /mascotas/productos/`.
- `info_clinica`: busca el trozo más parecido en `corpus/` con `buscador.py`. Solo entran los documentos con `Audiencia: comprador`; `protocolo_atencion_interno.md` dice `Audiencia: interno` y el indexador lo salta.
- `pregunta_urgencia`: no calcula nada. Contesta `RESPUESTA_URGENCIA`, manda a la sección Atención y solo pregunta a `recomendar` por su `/salud` si está disponible.

El asistente no toca la base de datos directamente: su servicio en `docker-compose.yml` no tiene variables de PostgreSQL y su `requirements.txt` no trae Django ni un driver. «Consultar datos vivos» significa pedírselos por HTTP a `pedidos`, que es el único que habla con la base.

### Por qué el asistente nunca decide la urgencia

1. **En el código no hay forma de que lo haga.** En `backend/asistente/` no se importa `reglas.py` ni se llama a `/sugerir`. Cuando contesta sobre un folio, `_por_folio()` repite lo que ya guardó `pedidos` (`nivel`, `motivo`, `corregido_por_reglas`, `plan_b`) y no recalcula nada.
2. **No tiene los datos.** El recomendador necesita los 8 campos de `recomendar/caso.py` (especie, edad, síntoma, horas, si come y toma, sangrado o convulsión, vacunas y medicación). Una frase como «mi perro no quiere comer» no los trae, y adivinarlos sería inventar la decisión.
3. **Una sola fuente de verdad.** Si el asistente tuviera su propia lógica de urgencia habría dos criterios que pueden contradecirse, y las reglas de seguridad son justo lo que no puede fallar. Por eso el servicio de recomendación es el único que fija el nivel (regla 4 de `docs/arquitectura.md`).
4. **Un clasificador de texto se equivoca.** En su prueba acierta 75.9 % sobre 29 frases que no vio (`entrenar_asistente.py`, README). Eso sirve para elegir una respuesta informativa, pero no para decidir qué tan pronto se atiende a un animal.

### Por qué los dos `.joblib` están solo en el servidor

- **Dónde están.** Los `Dockerfile` de `recomendar` y `asistente` hacen `COPY . .`, así que `modelo/` queda dentro de cada imagen. En `app/` no hay ningún `.joblib`, no hay `assets` en `pubspec.yaml` y nada en `lib/` los menciona.
- **Es un formato de Python.** Un `.joblib` es un pickle de scikit-learn: Flutter (Dart) no lo puede leer, y cargar un pickle ejecuta código, por lo que no es algo que se reparta a dispositivos de otras personas.
- **Las reglas no se pueden saltar.** Si el modelo estuviera en la app, quien modifique el cliente podría quitar las reglas de seguridad. En el servidor, el cliente solo manda 8 datos y recibe el resultado.
- **Una sola copia que actualizar.** Reentrenar es copiar el `.joblib` a `backend/recomendar/modelo/` y reconstruir una imagen. Si estuviera en la app habría que publicar de nuevo el apk y la web, y el Random Forest pesa 7 MB.
- **Misma versión de scikit-learn.** Ambos servicios fijan `scikit-learn==1.9.1` en su `requirements.txt`, que es una condición para que el modelo guardado se cargue bien. En el servidor eso se controla; en los dispositivos de los usuarios no.

## 3. Arquitectura actual y patrones observados

### Microservicios con gateway (no es un monolito)

La evidencia está en el código, no solo en la documentación:

- `backend/docker-compose.yml` define servicios separados: `db` (PostgreSQL), `migrar`, `pedidos` (Django), `recomendar` (Flask), `asistente` (Flask) y `gateway` (nginx). Cada uno tiene su propio `Dockerfile` y su propio `requirements.txt`.
- **Solo el gateway publica un puerto**: `"8080:80"`. Los demás escuchan dentro de la red de Docker: pedidos en 8000, recomendar en 8002 y asistente en 8003, y se hablan por nombre (`RECOMENDAR_URL: http://recomendar:8002`).
- `backend/gateway/nginx.conf` reparte por ruta: `= /mascotas/recomendar/` a `recomendar`, `= /mascotas/asistente/` al `asistente`, el resto de `/mascotas/` a `pedidos`, y `/salud/<servicio>` a cada uno. Todo lo demás sirve la web de Flutter.
- Hay despliegue y falla independiente: `resolver 127.0.0.11 valid=5s` hace que nginx busque el servicio en cada petición, así que si `recomendar` está apagado el gateway sigue vivo y falla solo esa ruta (el JSON de `/_servicio_caido`).
- La IA se llama por red, no con un `import`: `cliente_recomendar.sugerir()` hace `requests.post(f"{settings.RECOMENDAR_URL}/sugerir", ..., timeout=settings.RECOMENDAR_ESPERA_SEGUNDOS)`, con 3 segundos de espera.
- Solo `pedidos` tiene base de datos (`settings.py` elige PostgreSQL si hay `POSTGRES_HOST`, y SQLite si no).

Esto contrasta con mi actividad de arquitectura, donde con una sola imagen, un solo `gunicorn` y llamadas con `import` era un monolito + API. Aquí cada pieza se despliega por separado, y por eso aparecen problemas que en el monolito no existían: la espera máxima, el plan B y el contrato de datos entre servicios.

### Patrones que sí aparecen en el código

| Patrón | Archivo exacto | Qué problema resuelve |
| --- | --- | --- |
| **Strategy** (modelos) | `recomendar/recomendador.py`: la clase abstracta `RecomendadorIA`, el diccionario `MODELOS` y `obtener_recomendador(clave)` | Cambiar entre árbol, Random Forest y red sin tocar quien lo usa. `app.py` solo pasa la clave `modelo`. |
| **Strategy** (reglas) | `recomendar/reglas.py`: la lista `REGLAS` y `nivel_minimo()` | Evitar una cadena de `if`. Cada regla es una función con el mismo contrato y agregar una es escribirla y ponerla en la lista. |
| **Adapter** | `RecomendadorSklearn` en `recomendar/recomendador.py` | El modelo habla en `predict_proba`; la plataforma habla en niveles y motivos. |
| **Adapter** (del lado de pedidos) | `pedidos/mascotas/cliente_recomendar.py`: `Sugerencia.desde_json()` y las excepciones `RecomendarNoDisponible` y `RecomendarRechazo` | Si `recomendar` cambia su JSON, solo se toca este archivo. Además separa «falló el servicio» de «mandaron mal el caso». |
| **Repository** sobre el ORM | `pedidos/mascotas/repositorio.py` (`listar_productos`, `crear_pedido`, `obtener_pedido`…) sobre `models.py` | Que las vistas no tengan consultas del ORM repetidas. Además el folio se genera en un solo lugar (`_nuevo_folio`). |
| **Facade** | `crear_pedido` en `pedidos/mascotas/views.py` | La app hace una sola llamada y la vista hace los cuatro pasos: validar (`leer_caso`), pedir el nivel, guardar y armar la respuesta. |
| **Gateway** | `gateway/nginx.conf` | Que Flutter conozca una sola dirección y no la de cada servicio. También concentra CORS y el JSON de error cuando un servicio no responde. |
| **Front Controller** | `plataforma/urls.py` y `mascotas/urls.py` (el despachador de Django) | Todas las peticiones entran por un punto y se reparten a la vista. Lo da el propio framework. |
| **MVC / MTV** | `models.py` y `views.py` | Separar datos y lógica. En Django la «vista» devuelve JSON con `JsonResponse` y no hay plantillas. |
| **Timeout + plan B** (degradación controlada) | `views.py` (`_plan_b`) y `settings.py` (`RECOMENDAR_ESPERA_SEGUNDOS = 3`) | Que la solicitud no se pierda si `recomendar` no responde: se guarda como `urgente` con `plan_b=True` y responde 503. No es un *Circuit Breaker* completo, porque no lleva la cuenta de fallos ni «abre» el circuito. |

**Los que no aplican.** *Observer*: después de guardar una solicitud no pasa nada más, así que no hay nadie que suscribir. *BFF*: la web y el móvil piden exactamente el mismo JSON y una sola puerta alcanza. *Singleton* como patrón: `@lru_cache` en `obtener_recomendador` y `obtener_modelo` es una caché para cargar el `.joblib` una sola vez por proceso (con `--workers 2`, una vez por cada worker), no una clase singleton.

## 4. Cliente único en Flutter (web y móvil)

Todo el cliente está en `app/lib/` y compila a navegador y a Android sin ramas por plataforma: no hay `kIsWeb` ni `Platform` en el código.

**Qué se mantiene igual**

- **Widgets y pantallas:** `lib/pantallas/` (Atención, Catálogo, Folios, Asistente) y `lib/widgets/`.
- **Un solo punto de salida a la red:** `lib/servicios/api_mascotas.dart`, con el paquete `http`, que funciona igual en web y en móvil. Todas las llamadas pasan por `_llamar`/`_llamarCrudo` (10 segundos de espera y mensajes de error claros con `ErrorApi`).
- **Solo JSON:** `lib/modelos/*.dart` convierten con `fromJson` y los prueba `app/test/modelos_test.dart`.
- **Cero reglas de negocio en Dart.** Busqué la lógica de decisión y no hay nada como «24 horas» o «sin comer». Lo único parecido son los rangos de los campos (`atencion.dart`: edad de 0 a 300 meses, horas de 0 a 720), que son validación de formulario y repiten el contrato que el servidor vuelve a validar (`recomendar/caso.py`, `pedidos/mascotas/caso.py`). `tema.dart` solo asigna un color a cada nivel. Quién decide es siempre el servidor.

**Qué cambia**

| Dónde corre | Cómo se ejecuta | URL base | Particularidad |
| --- | --- | --- | --- |
| Chrome en desarrollo | `flutter run -d chrome` | `http://127.0.0.1:8080` (el valor por defecto de `urlBase`) | La app sale de un puerto distinto al del gateway, así que es otro origen y el navegador exige **CORS**. |
| Web servida por el gateway | `flutter build web` → `app/build/web`, que `docker-compose.yml` monta en `/usr/share/nginx/html` | `http://127.0.0.1:8080` | Misma página y misma API en el puerto 8080, es el mismo origen. |
| Emulador de Android | `flutter build apk --release --dart-define=URL_BASE=http://10.0.2.2:8080` | `http://10.0.2.2:8080` | `127.0.0.1` dentro del emulador es el propio emulador; `10.0.2.2` es el alias de la computadora anfitriona. |
| Celular físico (`.apk`) | Igual, con `URL_BASE=http://<IP-de-la-PC>:8080` | IP de la computadora en la misma red | Hay que abrir el puerto 8080 en el firewall de la computadora. |

- **La URL se fija al compilar:** `const urlBase = String.fromEnvironment('URL_BASE', defaultValue: 'http://127.0.0.1:8080')`. Para cambiarla hay que volver a compilar.
- **CORS solo importa en el navegador.** Lo ponen `gateway/nginx.conf` (`Access-Control-Allow-Origin "*" always` y las respuestas `204` a `OPTIONS`) y, para cuando se corre Django sin gateway, `plataforma/cors.py`. Con el gateway, `proxy_hide_header` quita los encabezados de Django para que no se dupliquen. Una app Android no pasa por CORS.
- **Lo que pide Android:** en `android/app/src/main/AndroidManifest.xml`, el permiso `INTERNET` (sin él el apk de release no sale a la red) y `usesCleartextTraffic="true"`, porque el gateway usa `http` y no `https`.

## 5. Conclusión técnica y aprendizajes

**El problema arquitectónico más importante** fue decidir **dónde vive la decisión de urgencia**, y que siga siendo una sola aunque ahora la usen cuatro piezas distintas. `recomendar` la calcula, `pedidos` la guarda, el asistente la cuenta y Flutter la muestra, y solo la primera puede fijarla. De ahí salen casi todas las decisiones que vi en el código: las reglas en un archivo aparte y fuera del cliente, los dos `.joblib` solo en el servidor, un asistente que remite al formulario en vez de adivinar, y un plan B que ante la duda asigna `urgente` y no «normal». En segundo lugar, el cliente único: la misma app sirve a web y móvil porque hay una sola puerta, y lo único que cambia es la URL base y los permisos de red de cada plataforma.

**Qué aprendí.** Partir un monolito en servicios no es solo copiar archivos a otra carpeta: aparecen decisiones nuevas, como cuánto esperar, qué hacer si el otro servicio no contesta, y quién es el dueño de cada regla. Mi actividad de arquitectura lo decía en teoría («con un `import` no hay a quién esperarle»); en este código se ve en `cliente_recomendar.py` y en `_plan_b`. También que un patrón se justifica por el problema que evita: aquí los que están (Strategy, Adapter, Repository, Gateway) tienen un problema concreto, y los que no (Observer, BFF) se dejaron fuera con razón.
