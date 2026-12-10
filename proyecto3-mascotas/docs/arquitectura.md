# Arquitectura actual

En una frase: **una sola app de Flutter (web y Android) que habla con una sola puerta (el gateway), y esa puerta reparte el trabajo entre tres servicios pequeños y una base de datos.**

## 1. Vista general

```mermaid
flowchart TB
    subgraph clientes["Clientes (el mismo código de Flutter)"]
        web["Navegador<br/>flutter build web"]
        movil["Android<br/>apk"]
    end

    subgraph docker["Docker Compose"]
        gw{{"gateway<br/>nginx · puerto 8080<br/>la única puerta"}}

        subgraph servicios["Servicios"]
            ped["pedidos<br/>Django · 8000<br/>catálogo y folios"]
            rec["recomendar<br/>Flask · 8002<br/>modelos y reglas"]
            asi["asistente<br/>Flask · 8003<br/>chat del comprador"]
        end

        db[("db<br/>PostgreSQL")]
    end

    web -->|"http"| gw
    movil -->|"http"| gw
    gw -->|"/mascotas/productos<br/>/mascotas/pedidos"| ped
    gw -->|"/mascotas/recomendar/"| rec
    gw -->|"/mascotas/asistente/"| asi
    ped -->|"¿qué nivel le toca?"| rec
    asi -->|"folios y catálogo"| ped
    asi -->|"¿estás disponible?"| rec
    ped --> db

    classDef cliente fill:#e8f1fb,stroke:#3b78b5,color:#12324f
    classDef puerta fill:#fff1d6,stroke:#c98a1b,color:#4d3304
    classDef servicio fill:#e6f5ea,stroke:#3d8b57,color:#12361f
    classDef datos fill:#f1e8f7,stroke:#8452a3,color:#2e1740
    class web,movil cliente
    class gw puerta
    class ped,rec,asi servicio
    class db datos
```

Lo importante: Flutter solo conoce la dirección del gateway. Nunca llama a `pedidos`, `recomendar` ni `asistente` directamente, y de todos los contenedores solo el gateway publica un puerto hacia afuera.

## 2. Qué hace cada pieza

| Pieza | Tecnología | Qué hace | Dónde está |
| --- | --- | --- | --- |
| **gateway** | nginx | Recibe todo, reparte las rutas, sirve la web ya construida y pone los encabezados CORS | `backend/gateway/` |
| **pedidos** | Django | Catálogo con búsqueda, solicitudes con folio, consulta por folio. Es el único que habla con la base | `backend/pedidos/` |
| **recomendar** | Flask, scikit-learn | Carga los 3 modelos `.joblib` y aplica las reglas de seguridad. No toca la base | `backend/recomendar/` |
| **asistente** | Flask, scikit-learn | Detecta qué pregunta el comprador y responde con datos reales o con los documentos de la clínica | `backend/asistente/` |
| **db** | PostgreSQL | Guarda productos y solicitudes | volumen `datos` |
| **migrar** | Django | Corre una sola vez al arrancar: crea las tablas y carga los 12 productos de prueba | `docker-compose.yml` |
| **app** | Flutter | La interfaz, en navegador y en Android | `app/` |

## 3. A dónde va cada ruta

| Ruta que pide la app | La atiende | Para qué |
| --- | --- | --- |
| `GET /mascotas/productos/?q=` | pedidos | Catálogo y búsqueda |
| `GET /mascotas/pedidos/<folio>/` | pedidos | Consultar una solicitud |
| `POST /mascotas/pedidos/` | pedidos (que consulta a recomendar) | Recomendar, guardar y dar el folio |
| `POST /mascotas/recomendar/` | recomendar | Recomendar sin guardar |
| `POST /mascotas/asistente/` | asistente | Preguntarle al chat |
| `GET /salud/<servicio>` | el servicio que se nombre | Ver si responde |
| cualquier otra | gateway | La página de la app |

## 4. Recorridos paso a paso

### Registrar una solicitud

```mermaid
sequenceDiagram
    autonumber
    participant A as App Flutter
    participant G as gateway
    participant P as pedidos
    participant R as recomendar
    participant D as db

    A->>G: POST /mascotas/pedidos/ (el caso de la mascota)
    G->>P: lo reenvía
    P->>P: valida el caso
    P->>R: POST /sugerir
    R->>R: el modelo predice y las reglas pueden subir el nivel
    R-->>P: nivel, confianza y si las reglas lo corrigieron
    P->>D: guarda la solicitud con su folio
    P-->>G: 201 con el folio y el resultado
    G-->>A: la app muestra el nivel y el folio
```

### Preguntarle al asistente por un folio

```mermaid
sequenceDiagram
    autonumber
    participant A as App Flutter
    participant G as gateway
    participant S as asistente
    participant P as pedidos

    A->>G: POST /mascotas/asistente/ ("¿cómo va el folio MAS-1A2B?")
    G->>S: lo reenvía
    S->>S: el modelo de intención detecta "rastreo de folio"
    S->>P: GET /mascotas/pedidos/MAS-1A2B/
    P-->>S: los datos reales de la solicitud
    S-->>G: respuesta con lo que encontró y de dónde salió
    G-->>A: la app lo muestra en el chat
```

El asistente no decide urgencias. Si preguntan "¿qué tan urgente es?", los manda a la sección Atención, porque el recomendador necesita 8 datos que una frase no trae.

### Cuando `recomendar` está apagado (plan B)

```mermaid
sequenceDiagram
    autonumber
    participant A as App Flutter
    participant G as gateway
    participant P as pedidos
    participant R as recomendar
    participant D as db

    A->>G: POST /mascotas/pedidos/
    G->>P: lo reenvía
    P->>R: POST /sugerir
    R--xP: no responde (espera máxima configurada)
    P->>D: guarda la solicitud como urgente, marcada como plan B
    P-->>G: 503 con folio y aviso
    G-->>A: la app avisa que se asignó "urgente" por precaución
```

La solicitud no se pierde y, ante la duda, se asigna el nivel más alto.

## 5. Qué pasa si se apaga algo

| Si se apaga | Qué sigue funcionando | Qué falla |
| --- | --- | --- |
| recomendar | Catálogo, folios y chat | La recomendación; las solicitudes se guardan como `urgente` (plan B) |
| pedidos | Recomendación y chat de documentos | Catálogo, registro y consulta de folios |
| asistente | Todo lo demás | Solo el chat |
| db | Recomendación y chat de documentos | Catálogo y folios (no hay plan B para la base) |
| gateway | Nada desde la app | Todo, porque es la única puerta |

La app trae un botón **Servicios** que muestra cuál no responde.

## 6. Web y Android

El código de Flutter es el mismo. Solo cambia la dirección del gateway, que se fija al compilar con `--dart-define=URL_BASE=...`:

| Dónde corre | URL base |
| --- | --- |
| Navegador, en la misma computadora que Docker | `http://127.0.0.1:8080` (por defecto) |
| Emulador de Android | `http://10.0.2.2:8080` |
| Celular físico | `http://IP-de-la-PC:8080` (mismo WiFi) |

## 7. Cómo se construye y se publica (GitHub Actions)

```mermaid
flowchart LR
    push["push a main<br/>o tag v*"] --> backend["backend<br/>levanta Compose y prueba<br/>catálogo, recomendación,<br/>folio y asistente"]
    push --> app["app<br/>flutter analyze<br/>build web y apk"]
    app --> art["artefactos<br/>mascotas-web<br/>mascotas-apk"]
    backend --> pub["publicar<br/>solo si fue un tag"]
    app --> pub
    pub --> rel["apk en Releases"]

    classDef paso fill:#e8f1fb,stroke:#3b78b5,color:#12324f
    classDef salida fill:#e6f5ea,stroke:#3d8b57,color:#12361f
    class push,backend,app,pub paso
    class art,rel salida
```

El archivo es `.github/workflows/mascotas-proyecto3.yml`. Para sacar una versión: `git tag v1.0.0` y `git push origin v1.0.0`.

## 8. Reglas de la arquitectura

1. Flutter solo habla con el gateway.
2. Los servicios se hablan entre ellos por su nombre dentro de la red de Docker, nunca por una IP.
3. Solo `pedidos` toca la base de datos.
4. Solo `recomendar` decide el nivel de atención; el asistente remite a él.
5. Si un servicio cae, el gateway sigue vivo y solo falla esa parte.
