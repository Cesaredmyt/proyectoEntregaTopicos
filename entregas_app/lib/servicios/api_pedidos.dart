import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modelos/paquete.dart';
import '../modelos/pedido.dart';

// Chrome: 127.0.0.1 | emulador Android: 10.0.2.2 | celular físico: IP de la PC en el WiFi.
// Se cambia al correr: flutter run --dart-define=URL_BASE=http://10.0.2.2:8080
const urlBase = String.fromEnvironment('URL_BASE', defaultValue: 'http://127.0.0.1:8080');

class ErrorApi implements Exception {
  final String mensaje;

  const ErrorApi(this.mensaje);

  @override
  String toString() => mensaje;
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

Future<Pedido> crearPedido(Paquete paquete, String modelo) async {
  final cuerpo = {...paquete.toJson(), 'modelo': modelo};

  final http.Response respuesta;
  try {
    respuesta = await http
        .post(
          Uri.parse('$urlBase/pedidos'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(cuerpo),
        )
        .timeout(const Duration(seconds: 10));
  } on TimeoutException {
    throw const ErrorApi('El servidor tardó demasiado en responder.');
  } catch (_) {
    throw ErrorApi('No se pudo conectar con $urlBase. ¿Está corriendo docker compose?');
  }

  Map<String, dynamic> datos;
  try {
    datos = jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
  } catch (_) {
    throw ErrorApi('El gateway respondió ${respuesta.statusCode} sin datos. ¿Pedidos está apagado?');
  }

  // 201 = pedido normal. 503 con plan_b = el pedido sí se creó, pero sin el modelo.
  final planB = respuesta.statusCode == 503 && datos['plan_b'] == true;
  if (respuesta.statusCode == 201 || planB) {
    return Pedido.fromJson(datos);
  }
  throw ErrorApi('Error ${respuesta.statusCode}: ${datos['error'] ?? 'respuesta inesperada'}');
}
