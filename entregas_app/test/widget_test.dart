import 'package:entregas_app/main.dart';
import 'package:entregas_app/modelos/paquete.dart';
import 'package:entregas_app/modelos/pedido.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Paquete arma el JSON con volumen, 0/1 y los 14 campos', () {
    const paquete = Paquete(
      distanciaKm: 12.64,
      pesoKg: 0.31,
      largoCm: 10,
      anchoCm: 10,
      altoCm: 10,
      valorDeclaradoMxn: 4603,
      horaSalida: 3,
      fragil: true,
      refrigerado: false,
      prioridad: 'mismo_dia',
      zonaDestino: 'periferia',
      clima: 'despejado',
      trafico: 'medio',
    );

    final json = paquete.toJson();

    expect(json.length, 14);
    expect(json['volumen_l'], 1.0);
    expect(json['fragil'], 1);
    expect(json['refrigerado'], 0);
  });

  test('Pedido lee la respuesta normal del servidor', () {
    final pedido = Pedido.fromJson({
      'folio': 'EA7CB6FB',
      'medio': 'moto',
      'motivo': 'árbol de decisión, confianza 13%',
      'plan_b': false,
      'corregido_por_reglas': true,
      'preferido_por_modelo': 'dron',
      'modelo_nombre': 'Árbol de decisión',
      'plan': {'minutos': 22, 'indicacion': 'ruta por avenidas'},
      'ranking': [
        {'medio': 'dron', 'confianza': 0.841},
        {'medio': 'moto', 'confianza': 0.131},
      ],
      'descartados': [
        {'medio': 'dron', 'confianza': 0.841},
      ],
      'recorrido': ['gateway', 'pedidos', 'recomendar'],
      'proceso': [
        {'paso': 1, 'titulo': 'Paquete recibido', 'detalle': 'La vista valida los 14 campos.'},
      ],
    });

    expect(pedido.corregidoPorReglas, true);
    expect(pedido.minutos, 22);
    expect(pedido.ranking.length, 2);
    expect(pedido.descartados, {'dron'});
    expect(pedido.recorrido.length, 3);
    expect(pedido.proceso.first.titulo, 'Paquete recibido');
  });

  test('Pedido lee la respuesta del plan B, sin plan ni ranking', () {
    final pedido = Pedido.fromJson({
      'folio': 'BA8DCDE9',
      'medio': 'camioneta',
      'motivo': 'recomendar no respondió a tiempo',
      'plan_b': true,
    });

    expect(pedido.planB, true);
    expect(pedido.minutos, isNull);
    expect(pedido.ranking, isEmpty);
  });

  testWidgets('El formulario vacío muestra los errores y no manda nada', (tester) async {
    tester.view.physicalSize = const Size(1400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AppEntregas());
    await tester.pump(const Duration(seconds: 1)); // deja terminar la revisión de servicios

    expect(find.text('Aquí aparecerá tu pedido'), findsOneWidget);

    await tester.ensureVisible(find.text('Crear pedido').last);
    await tester.tap(find.text('Crear pedido').last);
    await tester.pump();

    expect(find.text('Este dato es obligatorio.'), findsWidgets);
    expect(find.text('Elige una opción.'), findsNWidgets(4));
  });
}
