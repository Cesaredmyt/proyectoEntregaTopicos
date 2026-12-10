# Auditoría del proyecto con IA

Responsable: José Antonio Medina Ayala

Esta auditoría parte de la que hicimos en equipo para el Proyecto 1 (`Auditoría de proyecto con IA libre`), con modelos locales en Ollama (`gemma3:4b`, `gemma4:e4b` y `qwen2.5-coder:7b`). Se siguió el mismo método de la página del curso: paquete de contexto sin secretos, el mismo prompt, segunda opinión, verificación de cada hallazgo en el código y tabla de resultados. Esta vez se hizo sobre el Proyecto 3, con modelos de Claude.

## Herramientas y método

- IA A: Claude Opus 5.5. Revisó el repositorio completo y corrió búsquedas sobre el código.
- IA B: Claude Sonnet 5.5, como segunda opinión. Solo recibió un paquete de contexto sin secretos: árbol de archivos, tabla de endpoints, `nginx.conf`, `views.py`, `cliente_recomendar.py`, `recomendar/app.py`, `reglas.py`, `api_mascotas.dart` y `docker-compose.yml`.
- Usamos modelos de Claude porque tenemos acceso pagado a ellos. Frente a un modelo local con Ollama, que sin conexión solo corre versiones pequeñas y con poco contexto, pudieron revisar el repositorio completo, buscar en el código y cruzar archivos entre sí.
- A las dos se les pidió lo mismo: hallazgos numerados con severidad, archivo, evidencia, riesgo y una comprobación de 5 minutos, separando hechos de hipótesis.
- Cada hallazgo se verificó a mano en el código antes de aceptarlo.

### Qué le dimos a la IA y qué no

| | IA A (Opus) | IA B (Sonnet) |
|---|---|---|
| Dominio, arquitectura y tabla de endpoints | Sí | Sí |
| Árbol de archivos del proyecto | Sí | Sí |
| Código | El repositorio completo, con búsquedas | Siete archivos completos: `nginx.conf`, `views.py`, `cliente_recomendar.py`, `recomendar/app.py`, `reglas.py`, `api_mascotas.dart` y `docker-compose.yml` |
| Secretos (`.env`, llaves, `key.properties`) | No hay en el repo; se revisó antes | No |
| Datasets, modelos `.joblib`, base de datos, capturas y video | No | No |
| Historial de Git e informes individuales | No | No |

### Prompt

Se usó el prompt de la auditoría del Proyecto 1, con las cinco tareas que pide la página: hallazgos numerados con severidad, archivo, evidencia, riesgo y una comprobación de cinco minutos; separar hechos de hipótesis; señalar contradicciones con los requisitos (modelo en el servidor, el mismo front para web y móvil, sin secretos en el repo); no inventar archivos ni rutas; y terminar con las cinco comprobaciones manuales más útiles antes de la demo.

<details>
<summary>Paquete de contexto que recibió la IA B (clic para abrir)</summary>

````
# Paquete de contexto para la auditoría (sin secretos)

Dominio: veterinaria. Recomienda el nivel de atención de una mascota (leve, normal, prioritaria, urgente) y tiene un asistente de chat para el comprador.
Arquitectura: microservicios con gateway nginx (:8080) -> pedidos (Django + PostgreSQL), recomendar (Flask, 3 .joblib + reglas), asistente (Flask, intención TF-IDF + documentos). App Flutter web y Android.

## Endpoints
| `GET /mascotas/productos/?q=` | Catálogo y búsqueda por nombre |
| `GET /mascotas/productos/<id>/` | Detalle |
| `POST /mascotas/recomendar/` | Recomendación, sin guardar |
| `POST /mascotas/pedidos/` | Recomienda, guarda y da el folio |
| `GET /mascotas/pedidos/` | Lista las 50 solicitudes más recientes |
| `GET /mascotas/pedidos/<folio>/` | Consulta por folio |
| `POST /mascotas/asistente/` | Pregunta al asistente: `{"mensaje": "..."}` |

## Árbol
./README.md
./app/lib/main.dart
./app/lib/modelos/caso.dart
./app/lib/modelos/mensaje.dart
./app/lib/modelos/producto.dart
./app/lib/modelos/recomendacion.dart
./app/lib/modelos/solicitud.dart
./app/lib/pantallas/atencion.dart
./app/lib/pantallas/catalogo.dart
./app/lib/pantallas/chat_asistente.dart
./app/lib/pantallas/detalle_producto.dart
./app/lib/pantallas/folios.dart
./app/lib/servicios/api_mascotas.dart
./app/lib/tema.dart
./app/lib/widgets/avisos.dart
./app/lib/widgets/barra_superior.dart
./app/lib/widgets/caja_pagina.dart
./app/lib/widgets/campo_numero.dart
./app/lib/widgets/dibujos.dart
./app/lib/widgets/encabezado.dart
./app/lib/widgets/estado_servicios.dart
./app/lib/widgets/interruptor_tarjeta.dart
./app/lib/widgets/opciones_pastilla.dart
./app/lib/widgets/panel_resultado.dart
./app/lib/widgets/rejilla.dart
./app/lib/widgets/selector_especie.dart
./app/lib/widgets/tarjeta.dart
./app/lib/widgets/tarjeta_modelo.dart
./backend/asistente/Dockerfile
./backend/asistente/app.py
./backend/asistente/asistente.py
./backend/asistente/buscador.py
./backend/asistente/clientes.py
./backend/asistente/indexar.py
./backend/asistente/indice/indice.md
./backend/dataset-asistente/entrenar_asistente.py
./backend/dataset-urgencia/comparar_algoritmos.py
./backend/dataset-urgencia/entrenar_arbol.py
./backend/dataset-urgencia/entrenar_modelos.py
./backend/dataset-urgencia/generar_dataset.py
./backend/docker-compose.yml
./backend/gateway/nginx.conf
./backend/pedidos/Dockerfile
./backend/pedidos/manage.py
./backend/pedidos/mascotas/__init__.py
./backend/pedidos/mascotas/apps.py
./backend/pedidos/mascotas/caso.py
./backend/pedidos/mascotas/cliente_recomendar.py
./backend/pedidos/mascotas/migrations/0001_initial.py
./backend/pedidos/mascotas/migrations/0002_separar_recomendar.py
./backend/pedidos/mascotas/migrations/__init__.py
./backend/pedidos/mascotas/models.py
./backend/pedidos/mascotas/repositorio.py
./backend/pedidos/mascotas/urls.py
./backend/pedidos/mascotas/views.py
./backend/pedidos/plataforma/__init__.py
./backend/pedidos/plataforma/asgi.py
./backend/pedidos/plataforma/cors.py
./backend/pedidos/plataforma/settings.py
./backend/pedidos/plataforma/urls.py
./backend/pedidos/plataforma/wsgi.py
./backend/recomendar/Dockerfile
./backend/recomendar/app.py
./backend/recomendar/caso.py
./backend/recomendar/recomendador.py
./backend/recomendar/reglas.py
./docs/analisis_patrones.md
./docs/arquitectura.md

## backend/gateway/nginx.conf
```
server {
    listen 80;

    # DNS interno de Docker. Con esto nginx busca cada servicio en cada petición y no al arrancar:
    # si "recomendar" o "pedidos" están apagados, el gateway sigue vivo y solo esa ruta falla.
    resolver 127.0.0.11 valid=5s ipv6=off;

    set $pedidos http://pedidos:8000;
    set $recomendar_sugerir http://recomendar:8002/sugerir;
    set $pedidos_salud http://pedidos:8000/mascotas/salud/;
    set $recomendar_salud http://recomendar:8002/salud;
    set $asistente_preguntar http://asistente:8003/preguntar;
    set $asistente_salud http://asistente:8003/salud;

    # La app Flutter web (flutter build web) se sirve desde aquí. Si no está construida, solo falta esta página.
    root /usr/share/nginx/html;
    index index.html;

    # Si un servicio no contesta, el gateway se rinde pronto.
    proxy_connect_timeout 2s;

    # CORS: Flutter en Chrome (flutter run) corre en otro puerto que el gateway, y sin estos
    # encabezados el navegador bloquea la respuesta. "always" los pone también en los errores.
    add_header Access-Control-Allow-Origin "*" always;
    add_header Access-Control-Allow-Methods "GET, POST, OPTIONS" always;
    add_header Access-Control-Allow-Headers "Content-Type" always;

    # Cuando el servicio no existe o no contesta, el cliente recibe un JSON claro y no una página de nginx.
    error_page 502 504 /_servicio_caido;
    location = /_servicio_caido {
        internal;
        default_type application/json;
        return 502 '{"error": "un servicio no responde (gateway)"}';
    }

    location / {
        try_files $uri /index.html;
        # Que el navegador pregunte siempre si hay una versión nueva: sin esto guarda la app
        # vieja y después de "flutter build web" se sigue viendo el diseño anterior.
        expires -1;
    }

    # Solo el recomendador: el servicio recomendar tiene el modelo y las reglas.
    # El cliente no llama a la IP de ningún servicio, solo a esta puerta.
    location = /mascotas/recomendar/ {
        # El navegador pregunta con OPTIONS antes del POST; se contesta aquí.
        if ($request_method = OPTIONS) {
            return 204;
        }
        proxy_pass $recomendar_sugerir;
    }

    # El chat es de su propio servicio, que a su vez consulta a pedidos y a recomendar.
    location = /mascotas/asistente/ {
        if ($request_method = OPTIONS) {
            return 204;
        }
        proxy_pass $asistente_preguntar;
    }

    location = /salud/asistente {
        proxy_pass $asistente_salud;
    }

    # Todo lo demás de la API (catálogo y solicitudes con folio) es del servicio pedidos.
    location /mascotas/ {
        if ($request_method = OPTIONS) {
            return 204;
        }
        proxy_pass $pedidos;
        # Django responde con su propio CORS (para cuando se corre sin gateway); aquí lo pone el gateway.
        proxy_hide_header Access-Control-Allow-Origin;
        proxy_hide_header Access-Control-Allow-Methods;
        proxy_hide_header Access-Control-Allow-Headers;
        # Django solo acepta el nombre "pedidos" (ALLOWED_HOSTS), no importa desde dónde llegue el cliente.
        proxy_set_header Host pedidos;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Para revisar que cada servicio responde (la app los muestra como pastillas).
    location = /salud/pedidos {
        proxy_pass $pedidos_salud;
        proxy_hide_header Access-Control-Allow-Origin;
        proxy_hide_header Access-Control-Allow-Methods;
        proxy_hide_header Access-Control-Allow-Headers;
        proxy_set_header Host pedidos;
    }

    location = /salud/recomendar {
        proxy_pass $recomendar_salud;
    }
}
```

## backend/pedidos/mascotas/views.py
```
from dataclasses import asdict

from django.conf import settings
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_GET, require_POST

from . import cliente_recomendar, repositorio
from .caso import leer_caso

# Si recomendar no responde, el nivel más alto nunca queda por debajo de lo que exigen las reglas
# (igual que en el proyecto de entregas la camioneta es el medio que nunca rompe una regla).
NIVEL_POR_DEFECTO = "urgente"


def _json(datos, status=200):
    return JsonResponse(datos, status=status, json_dumps_params={"ensure_ascii": False})


def _error(mensaje, status=400, **extra):
    return _json({"servicio": "pedidos", "error": mensaje, **extra}, status)


def _producto_a_dict(producto):
    return {
        "id": producto.id,
        "nombre": producto.nombre,
        "categoria": producto.categoria,
        "especie": producto.especie,
        "precio": float(producto.precio),
        "existencias": producto.existencias,
        "descripcion": producto.descripcion,
    }


def _pedido_a_dict(pedido):
    return {
        "folio": pedido.folio,
        "nivel": pedido.nivel,
        "confianza": pedido.confianza,
        "corregido_por_reglas": pedido.corregido_por_reglas,
        "preferido_por_modelo": pedido.preferido_por_modelo,
        "motivo": pedido.motivo,
        "modelo": pedido.modelo,
        "plan_b": pedido.plan_b,
        "creado_en": pedido.creado_en.isoformat(),
        "caso": {
            "especie": pedido.especie,
            "edad_meses": pedido.edad_meses,
            "sintoma": pedido.sintoma,
            "horas_sintoma": pedido.horas_sintoma,
            "come_y_toma": pedido.come_y_toma,
            "sangrado_convulsion": pedido.sangrado_convulsion,
            "vacunas_al_dia": pedido.vacunas_al_dia,
            "medicacion": pedido.medicacion,
        },
    }


@require_GET
def salud(request):
    return _json({
        "servicio": "pedidos",
        "estado": "ok",
        "recomendar_url": settings.RECOMENDAR_URL,
        "base_de_datos": settings.DATABASES["default"]["ENGINE"].rsplit(".", 1)[-1],
        "productos": repositorio.contar_productos(),
    })


@require_GET
def productos(request):
    texto = (request.GET.get("q") or "").strip()
    lista = repositorio.listar_productos(texto)
    return _json({"productos": [_producto_a_dict(p) for p in lista]})


@require_GET
def producto(request, id_producto):
    encontrado = repositorio.obtener_producto(id_producto)
    if encontrado is None:
        return _error("producto no encontrado", 404)
    return _json(_producto_a_dict(encontrado))


# La misma ruta sirve para dos cosas: GET lista las solicitudes y POST registra una nueva.
@csrf_exempt
def pedidos(request):
    if request.method == "GET":
        return _json({"pedidos": [_pedido_a_dict(p) for p in repositorio.listar_pedidos()]})
    return crear_pedido(request)


@require_POST
def crear_pedido(request):
    caso, modelo, error = leer_caso(request.body)
    if error:
        return _json({"servicio": "pedidos", **error}, 400)

    recorrido = ["gateway", "pedidos"]

    try:
        sugerencia = cliente_recomendar.sugerir(caso, modelo)
    except cliente_recomendar.RecomendarNoDisponible as causa:
        return _plan_b(caso, modelo, recorrido, str(causa))
    except cliente_recomendar.RecomendarRechazo as rechazo:
        # El caso viene mal armado: es error de quien lo mandó. El plan B escondería el problema,
        # así que NO se crea la solicitud.
        return _error("recomendar rechazó el caso", rechazo.estado, detalle=rechazo.detalle)

    resultado = {**asdict(sugerencia), "plan_b": False}
    pedido = repositorio.crear_pedido(caso, modelo, resultado)
    respuesta = _pedido_a_dict(pedido)
    respuesta.update({
        "servicio": "pedidos",
        "modelo_nombre": sugerencia.modelo_nombre,
        "razones_reglas": sugerencia.razones_reglas,
        "ranking": sugerencia.ranking,
        "proceso": sugerencia.proceso,
        "recorrido": recorrido + ["recomendar"],
    })
    return _json(respuesta, 201)


def _plan_b(caso, modelo, recorrido, causa):
    motivo = f"{causa}; se asignó el nivel {NIVEL_POR_DEFECTO} por precaución, sin evaluar el caso"
    pedido = repositorio.crear_pedido(caso, modelo, {
        "nivel": NIVEL_POR_DEFECTO,
        "confianza": 0.0,
        "corregido_por_reglas": False,
        "preferido_por_modelo": "",
        "motivo": motivo,
        "plan_b": True,
    })
    respuesta = _pedido_a_dict(pedido)
    respuesta.update({
        "servicio": "pedidos",
        "error": "el servicio recomendar no estuvo disponible",
        "recorrido": recorrido + ["recomendar (sin respuesta)"],
    })
    # 503 avisa que recomendar falló; la solicitud sí quedó registrada, con su folio.
    return _json(respuesta, 503)


@require_GET
def pedido(request, folio):
    encontrado = repositorio.obtener_pedido(folio)
    if encontrado is None:
        return _error("folio no encontrado", 404)
    return _json(_pedido_a_dict(encontrado))
```

## backend/pedidos/mascotas/cliente_recomendar.py
```
"""Cliente del servicio recomendar. Pedidos no tiene el modelo: se lo pide a recomendar por red.

Aquí vive el Adapter del lado de pedidos: recomendar responde un JSON y el resto de la app
solo conoce `Sugerencia`. Si recomendar cambia su formato, solo se toca este archivo.
"""

from dataclasses import dataclass, field

import requests
from django.conf import settings


class RecomendarNoDisponible(Exception):
    """No respondió a tiempo, no hay conexión o contestó con un error suyo (500 o más)."""


class RecomendarRechazo(Exception):
    """Recomendar contestó que el caso viene mal armado (400). Es error de quien lo mandó."""

    def __init__(self, estado, detalle):
        super().__init__(f"recomendar rechazó el caso ({estado})")
        self.estado = estado
        self.detalle = detalle


@dataclass(frozen=True)
class Sugerencia:
    nivel: str
    confianza: float
    corregido_por_reglas: bool
    preferido_por_modelo: str
    motivo: str
    modelo: str
    modelo_nombre: str
    razones_reglas: list
    ranking: list
    proceso: list = field(default_factory=list)

    @classmethod
    def desde_json(cls, datos):
        return cls(
            nivel=datos["nivel"],
            confianza=datos["confianza"],
            corregido_por_reglas=datos["corregido_por_reglas"],
            preferido_por_modelo=datos["preferido_por_modelo"],
            motivo=datos["motivo"],
            modelo=datos["modelo"],
            modelo_nombre=datos["modelo_nombre"],
            razones_reglas=datos["razones_reglas"],
            ranking=datos["ranking"],
            proceso=datos["proceso"],
        )


def sugerir(caso, modelo):
    """Le pide a recomendar el nivel de atención. Lanza RecomendarNoDisponible o RecomendarRechazo."""
    cuerpo = {**caso, "modelo": modelo}
    try:
        respuesta = requests.post(
            f"{settings.RECOMENDAR_URL}/sugerir",
            json=cuerpo,
            timeout=settings.RECOMENDAR_ESPERA_SEGUNDOS,
        )
    except requests.RequestException as error:
        raise RecomendarNoDisponible("recomendar no respondió a tiempo") from error

    if respuesta.status_code >= 500:
        raise RecomendarNoDisponible(f"recomendar respondió con error {respuesta.status_code}")

    try:
        datos = respuesta.json()
    except ValueError as error:
        raise RecomendarNoDisponible("recomendar respondió algo que no es JSON") from error

    if respuesta.status_code != 200:
        raise RecomendarRechazo(respuesta.status_code, datos)

    try:
        return Sugerencia.desde_json(datos)
    except KeyError as error:
        raise RecomendarNoDisponible(f"recomendar respondió sin el campo {error}") from error
```

## backend/recomendar/app.py
```
from flask import Flask, jsonify, request

from caso import validar
from recomendador import MODELO_POR_DEFECTO, MODELOS, modelos_disponibles, obtener_recomendador

app = Flask(__name__)
app.json.ensure_ascii = False

# Calentamiento: la primera vez que se carga un modelo, Python importa scikit-learn y eso
# tarda unos segundos, más que la espera de pedidos. Se hace al arrancar con el modelo por defecto.
# Los otros se cargan la primera vez que se piden.
try:
    obtener_recomendador(MODELO_POR_DEFECTO)
except FileNotFoundError:
    pass


@app.get("/salud")
def salud():
    return jsonify({
        "servicio": "recomendar",
        "estado": "ok",
        "modelo_por_defecto": MODELO_POR_DEFECTO,
        "modelos": modelos_disponibles(),
    })


@app.post("/sugerir")
def sugerir():
    cuerpo = request.get_json(silent=True)
    if not isinstance(cuerpo, dict):
        return jsonify({"servicio": "recomendar", "error": "el cuerpo debe ser JSON"}), 400

    cuerpo = dict(cuerpo)
    modelo_id = cuerpo.pop("modelo", MODELO_POR_DEFECTO) or MODELO_POR_DEFECTO
    if modelo_id not in MODELOS:
        return jsonify({
            "servicio": "recomendar",
            "error": "modelo desconocido",
            "modelos": list(MODELOS.keys()),
        }), 400

    caso, error = validar(cuerpo)
    if error:
        return jsonify({"servicio": "recomendar", **error}), 400

    try:
        resultado = obtener_recomendador(modelo_id).explicar(caso)
    except FileNotFoundError as error:
        return jsonify({"servicio": "recomendar", "error": str(error)}), 503

    respuesta = resultado.a_dict()
    respuesta["servicio"] = "recomendar"
    return jsonify(respuesta)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8002)
```

## backend/recomendar/reglas.py
```
NIVELES = ("leve", "normal", "prioritaria", "urgente")


# Cada regla recibe el caso y devuelve el nivel MÍNIMO que exige, o None si no aplica.
# Las reglas de seguridad mandan sobre el modelo: nunca se puede quedar por debajo.
def sangrado_o_convulsion(caso):
    if caso["sangrado_convulsion"]:
        return "urgente", "sangrado o convulsión"


def dificultad_para_respirar(caso):
    if caso["sintoma"] == "dificultad_respirar":
        return "urgente", "dificultad para respirar"


def cria_con_vomito_o_diarrea(caso):
    if caso["edad_meses"] < 4 and caso["sintoma"] in ("vomito", "diarrea") and caso["horas_sintoma"] > 12:
        return "prioritaria", "cría con vómito o diarrea por más de 12 horas"


def sin_comer_ni_beber(caso):
    if not caso["come_y_toma"] and caso["horas_sintoma"] > 24:
        return "prioritaria", "más de 24 horas sin comer ni tomar agua"


# Reglas por especie. La fuente dice quién está en riesgo; el nivel mínimo es decisión del proyecto.
# https://www.petmd.com/cat/conditions/digestive/hepatic-lipidosis-cats-fatty-liver-disease
def gato_sin_comer(caso):
    sin_comer = caso["sintoma"] == "no_come" or not caso["come_y_toma"]
    if caso["especie"] == "gato" and sin_comer and caso["horas_sintoma"] >= 24:
        return "prioritaria", "gato con 24 horas o más sin comer"


# https://www.msdvetmanual.com/digestive-system/infectious-diseases-of-the-gastrointestinal-tract-in-small-animals/canine-parvovirus-infection-parvoviral-enteritis-in-dogs
def cachorro_sin_vacunas(caso):
    signos = ("vomito", "diarrea", "letargo", "no_come")
    if (caso["especie"] == "perro" and caso["edad_meses"] <= 6 and not caso["vacunas_al_dia"]
            and caso["sintoma"] in signos):
        return "urgente", "cachorro sin vacunas con signos compatibles con parvovirus"


# Strategy: cada regla es una función con el mismo contrato (recibe el caso, devuelve nivel y razón).
# Para agregar una regla se escribe la función y se pone en esta lista, sin cambiar nivel_minimo.
REGLAS = [sangrado_o_convulsion, dificultad_para_respirar, cria_con_vomito_o_diarrea, sin_comer_ni_beber,
          gato_sin_comer, cachorro_sin_vacunas]


def nivel_minimo(caso):
    """Devuelve el nivel mínimo que exigen las reglas y las razones que aplicaron."""
    minimo = "leve"
    razones = []
    for regla in REGLAS:
        resultado = regla(caso)
        if resultado is None:
            continue
        nivel, razon = resultado
        razones.append(razon)
        if NIVELES.index(nivel) > NIVELES.index(minimo):
            minimo = nivel
    return minimo, razones
```

## app/lib/servicios/api_mascotas.dart
```
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modelos/caso.dart';
import '../modelos/mensaje.dart';
import '../modelos/producto.dart';
import '../modelos/recomendacion.dart';
import '../modelos/solicitud.dart';

// La app solo habla con el gateway (una sola puerta). Nunca con la IP de pedidos o recomendar.
// Chrome: 127.0.0.1 | emulador Android: 10.0.2.2 | celular físico: IP de la PC en el WiFi.
// Se cambia al correr: flutter run --dart-define=URL_BASE=http://10.0.2.2:8080
const urlBase = String.fromEnvironment('URL_BASE', defaultValue: 'http://127.0.0.1:8080');

class ErrorApi implements Exception {
  final String mensaje;

  const ErrorApi(this.mensaje);

  @override
  String toString() => mensaje;
}

// Hace la llamada y devuelve (código, JSON). Cualquier fallo de red sale como ErrorApi con un mensaje claro.
Future<(int, Map<String, dynamic>)> _llamarCrudo(Future<http.Response> Function() peticion) async {
  final http.Response respuesta;
  try {
    respuesta = await peticion().timeout(const Duration(seconds: 10));
  } on TimeoutException {
    throw const ErrorApi('El servidor tardó demasiado en responder.');
  } catch (_) {
    throw ErrorApi('No se pudo conectar con $urlBase. ¿Está corriendo docker compose?');
  }

  try {
    final datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
    return (respuesta.statusCode, datos);
  } catch (_) {
    throw ErrorApi('El gateway respondió ${respuesta.statusCode} sin datos. ¿Algún servicio está apagado?');
  }
}

// Igual que _llamarCrudo, pero cualquier código de 400 para arriba es un error.
Future<Map<String, dynamic>> _llamar(Future<http.Response> Function() peticion) async {
  final (estado, datos) = await _llamarCrudo(peticion);
  if (estado >= 400) {
    throw ErrorApi('Error $estado: ${datos['error'] ?? 'respuesta inesperada'}');
  }
  return datos;
}

// Pregunta al gateway si un servicio responde ('pedidos' o 'recomendar'). Si no, lanza ErrorApi.
Future<Map<String, dynamic>> pedirSalud(String servicio) async {
  try {
    final respuesta = await http.get(Uri.parse('$urlBase/salud/$servicio')).timeout(const Duration(seconds: 5));
    if (respuesta.statusCode != 200) {
      throw ErrorApi('$servicio no responde (HTTP ${respuesta.statusCode})');
    }
    return jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
  } on ErrorApi {
    rethrow;
  } catch (_) {
    throw ErrorApi('$servicio no responde');
  }
}

Future<List<Producto>> listarProductos(String texto) async {
  final url = Uri.parse('$urlBase/mascotas/productos/').replace(queryParameters: {'q': texto});
  final datos = await _llamar(() => http.get(url));
  return (datos['productos'] as List<dynamic>)
      .map((item) => Producto.fromJson(item as Map<String, dynamic>))
      .toList();
}

Future<Producto> obtenerProducto(int id) async {
  final datos = await _llamar(() => http.get(Uri.parse('$urlBase/mascotas/productos/$id/')));
  return Producto.fromJson(datos);
}

Future<Map<String, dynamic>> _enviarCaso(String ruta, Caso caso, String modelo) {
  return _llamar(() => http.post(
        Uri.parse('$urlBase/mascotas/$ruta/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(caso.toJson(modelo: modelo)),
      ));
}

// Pide la recomendación sin guardar nada (el gateway la manda directo al servicio recomendar).
Future<Recomendacion> recomendar(Caso caso, String modelo) async {
  return Recomendacion.fromJson(await _enviarCaso('recomendar', caso, modelo));
}

// Registra la solicitud y devuelve el resultado con folio.
// 201 = normal. 503 con plan_b = la solicitud sí se registró, pero recomendar no respondió.
Future<Recomendacion> crearPedido(Caso caso, String modelo) async {
  final (estado, datos) = await _llamarCrudo(() => http.post(
        Uri.parse('$urlBase/mascotas/pedidos/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(caso.toJson(modelo: modelo)),
      ));
  final planB = estado == 503 && datos['plan_b'] == true;
  if (estado == 201 || planB) {
    return Recomendacion.fromJson(datos);
  }
  throw ErrorApi('Error $estado: ${datos['error'] ?? 'respuesta inesperada'}');
}

// Las solicitudes registradas, las más recientes primero.
Future<List<Solicitud>> listarSolicitudes() async {
  final datos = await _llamar(() => http.get(Uri.parse('$urlBase/mascotas/pedidos/')));
  return (datos['pedidos'] as List<dynamic>)
      .map((item) => Solicitud.fromJson(item as Map<String, dynamic>))
      .toList();
}

Future<RespuestaAsistente> preguntarAsistente(String mensaje) async {
  final datos = await _llamar(() => http.post(
        Uri.parse('$urlBase/mascotas/asistente/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mensaje': mensaje}),
      ));
  return RespuestaAsistente.fromJson(datos);
}

Future<Recomendacion> consultarFolio(String folio) async {
  final datos = await _llamar(() => http.get(Uri.parse('$urlBase/mascotas/pedidos/${Uri.encodeComponent(folio)}/')));
  return Recomendacion.fromJson(datos);
}
```

## backend/docker-compose.yml
```
# Cinco piezas, cada una en su contenedor:
#   gateway    nginx, la única puerta de entrada (puerto 8080)
#   pedidos    Django: catálogo y solicitudes con folio. Guarda en PostgreSQL
#   recomendar Flask: el modelo (.joblib) y las reglas de seguridad. No toca la base de datos
#   asistente  Flask: el chat. Modelo de intenciones y corpus; consulta a pedidos y recomendar
#   db         PostgreSQL
# Además "migrar" corre una sola vez: crea las tablas y carga los productos de prueba.

x-django: &django
  build: ./pedidos
  image: mascotas-pedidos
  environment:
    DJANGO_DEBUG: "0"
    DJANGO_SECRET_KEY: cambiar-en-produccion
    DJANGO_ALLOWED_HOSTS: pedidos,localhost,127.0.0.1
    POSTGRES_HOST: db
    POSTGRES_DB: mascotas
    POSTGRES_USER: mascotas
    POSTGRES_PASSWORD: mascotas
    RECOMENDAR_URL: http://recomendar:8002

services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: mascotas
      POSTGRES_USER: mascotas
      POSTGRES_PASSWORD: mascotas
    volumes:
      - datos:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U mascotas"]
      interval: 2s
      retries: 30

  migrar:
    <<: *django
    command: sh -c "python manage.py migrate --noinput && python manage.py loaddata productos.json"
    depends_on:
      db:
        condition: service_healthy

  pedidos:
    <<: *django
    depends_on:
      migrar:
        condition: service_completed_successfully

  recomendar:
    build: ./recomendar

  asistente:
    build: ./asistente
    environment:
      PEDIDOS_URL: http://pedidos:8000
      RECOMENDAR_URL: http://recomendar:8002

  gateway:
    image: nginx:1.27-alpine
    ports:
      - "8080:80"
    volumes:
      - ./gateway/nginx.conf:/etc/nginx/conf.d/default.conf:ro
      # La app Flutter web, si se construyó con "flutter build web" (opcional).
      - ../app/build/web:/usr/share/nginx/html:ro
    depends_on:
      - pedidos
      - recomendar
      - asistente

volumes:
  datos:
```
````

</details>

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

Comparado con la auditoría del Proyecto 1: con los modelos locales, ningún hallazgo de las IAs resultó ser un error real, y los dos problemas de verdad los encontramos nosotros abriendo los archivos. Esta vez sí salieron errores reales: IA A detectó que no había pruebas y que el plan B no se probaba en CI, e IA B detectó la regla de 24 horas. Los hallazgos de CORS y de valores tipo secreto se repitieron en las dos auditorías, con la misma conclusión: son de desarrollo y se aceptan para la demo.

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
