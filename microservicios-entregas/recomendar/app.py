from flask import Flask, jsonify, request

from medios import crear_medio
from recomendador import (
    CAMPOS,
    CAMPOS_NUMERICOS,
    MODELOS,
    modelos_disponibles,
    obtener_recomendador,
)

app = Flask(__name__)
app.json.ensure_ascii = False

# Calentamiento: la primera vez que se carga un modelo, Python importa scikit-learn y eso
# tarda unos 4 segundos, más que la espera de pedidos (3 s). Se hace al arrancar, con el
# árbol (el más ligero). El bosque y la red se siguen cargando la primera vez que se piden.
try:
    obtener_recomendador("arbol")
except FileNotFoundError:
    pass


@app.get("/salud")
def salud():
    return jsonify({
        "servicio": "recomendar",
        "estado": "ok",
        "modelos": modelos_disponibles(),
    })


@app.post("/sugerir")
def sugerir():
    cuerpo = request.get_json(silent=True)
    if not isinstance(cuerpo, dict):
        return jsonify({"servicio": "recomendar", "error": "el cuerpo debe ser JSON"}), 400

    modelo_id = cuerpo.pop("modelo", "arbol") or "arbol"
    if modelo_id not in MODELOS:
        return jsonify({
            "servicio": "recomendar",
            "error": "modelo desconocido",
            "modelos": list(MODELOS.keys()),
        }), 400

    faltantes = [campo for campo in CAMPOS if campo not in cuerpo]
    if faltantes:
        return jsonify({"servicio": "recomendar", "error": "faltan campos", "campos": faltantes}), 400

    try:
        for campo in CAMPOS_NUMERICOS:
            cuerpo[campo] = float(cuerpo[campo])
    except (TypeError, ValueError):
        return jsonify({"servicio": "recomendar", "error": f"el campo {campo} debe ser un número"}), 400

    try:
        recomendador = obtener_recomendador(modelo_id)
        resultado = recomendador.explicar(cuerpo)
    except FileNotFoundError as error:
        return jsonify({"servicio": "recomendar", "error": str(error)}), 503

    plan = crear_medio(resultado.medio).planear(cuerpo)
    respuesta = resultado.a_dict()
    respuesta["servicio"] = "recomendar"
    respuesta["plan"] = plan
    return jsonify(respuesta)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8002)
