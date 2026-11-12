"""Servicio pedidos: crea el pedido. No carga ningún .joblib: le pregunta a recomendar por red."""

import os
import uuid

import requests
from flask import Flask, jsonify, request

app = Flask(__name__)
app.json.ensure_ascii = False

RECOMENDAR_URL = os.environ.get("RECOMENDAR_URL", "http://localhost:8002")

ESPERA_SEGUNDOS = 3

MEDIO_POR_DEFECTO = "camioneta"

PEDIDOS = []

def guardar(paquete, medio, motivo):
    pedido = {
        "folio": uuid.uuid4().hex[:8].upper(),
        "medio": medio,
        "motivo": motivo,
        "paquete": paquete,
    }
    PEDIDOS.append(pedido)
    return pedido


@app.get("/salud")
def salud():
    return jsonify({
        "servicio": "pedidos",
        "estado": "ok",
        "recomendar_url": RECOMENDAR_URL,
        "pedidos_guardados": len(PEDIDOS),
    })


@app.post("/pedidos")
def crear():
    paquete = request.get_json(silent=True)
    if not isinstance(paquete, dict):
        return jsonify({"servicio": "pedidos", "error": "el cuerpo debe ser JSON"}), 400

    recorrido = ["gateway", "pedidos"]

    try:
        respuesta = requests.post(f"{RECOMENDAR_URL}/sugerir", json=paquete, timeout=ESPERA_SEGUNDOS)
    except requests.RequestException:
        return plan_b(paquete, recorrido, "recomendar no respondió a tiempo")

    # Recomendar contesto, pero con un error suyo se usa plan B.
    if respuesta.status_code >= 500:
        return plan_b(paquete, recorrido, f"recomendar respondió con error {respuesta.status_code}")

    sugerencia = respuesta.json()

    # Recomendar contestó que el paquete viene mal armado: es error de quien lo mandó.
    # El plan B escondería el problema, así que NO se crea el pedido.
    if respuesta.status_code != 200:
        return jsonify({
            "servicio": "pedidos",
            "error": "recomendar rechazó el paquete",
            "detalle": sugerencia,
        }), respuesta.status_code

    pedido = guardar(paquete, sugerencia["medio"], sugerencia["motivo"])
    return jsonify({
        "servicio": "pedidos",
        "plan_b": False,
        "folio": pedido["folio"],
        "medio": pedido["medio"],
        "motivo": pedido["motivo"],
        "modelo": sugerencia["modelo"],
        "modelo_nombre": sugerencia["modelo_nombre"],
        "preferido_por_modelo": sugerencia["preferido_por_modelo"],
        "corregido_por_reglas": sugerencia["corregido_por_reglas"],
        "plan": sugerencia["plan"],
        "ranking": sugerencia["ranking"],
        "descartados": sugerencia["descartados"],
        "proceso": sugerencia["proceso"],
        "recorrido": recorrido + ["recomendar"],
    }), 201


def plan_b(paquete, recorrido, causa):
    motivo = f"{causa}; se asignó el medio por defecto ({MEDIO_POR_DEFECTO})"
    pedido = guardar(paquete, MEDIO_POR_DEFECTO, motivo)
    return jsonify({
        "servicio": "pedidos",
        "error": "el servicio recomendar no estuvo disponible",
        "plan_b": True,
        "folio": pedido["folio"],
        "medio": pedido["medio"],
        "motivo": motivo,
        "modelo": None,
        "recorrido": recorrido + ["recomendar (sin respuesta)"],
    }), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8001)
