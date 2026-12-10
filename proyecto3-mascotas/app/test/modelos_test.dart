// Pruebas de los modelos: que la app lea bien el JSON que manda el gateway.
// Se corren con: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:mascotas_app/modelos/caso.dart';
import 'package:mascotas_app/modelos/mensaje.dart';
import 'package:mascotas_app/modelos/producto.dart';
import 'package:mascotas_app/modelos/recomendacion.dart';
import 'package:mascotas_app/modelos/solicitud.dart';

void main() {
  test('Caso se manda con 0/1 y solo incluye el modelo si se eligió', () {
    const caso = Caso(
      especie: 'gato',
      edadMeses: 24,
      sintoma: 'no_come',
      horasSintoma: 30,
      comeYToma: false,
      sangradoConvulsion: false,
      vacunasAlDia: true,
      medicacion: 'sin_medicacion',
    );

    final sinModelo = caso.toJson();
    expect(sinModelo['come_y_toma'], 0);
    expect(sinModelo['vacunas_al_dia'], 1);
    expect(sinModelo.containsKey('modelo'), isFalse);

    expect(caso.toJson(modelo: 'bosque')['modelo'], 'bosque');
  });

  test('Producto acepta precio entero o decimal', () {
    final producto = Producto.fromJson({
      'id': 1,
      'nombre': 'Arena para gato',
      'categoria': 'higiene',
      'especie': 'gato',
      'precio': 150,
      'existencias': 8,
      'descripcion': 'Bolsa de 10 kg',
    });
    expect(producto.precio, 150.0);
    expect(producto.nombre, 'Arena para gato');
  });

  test('Recomendacion normal trae ranking, proceso y folio', () {
    final r = Recomendacion.fromJson({
      'nivel': 'prioritaria',
      'confianza': 0.82,
      'corregido_por_reglas': true,
      'preferido_por_modelo': 'normal',
      'motivo': 'regla de 24 horas',
      'modelo_nombre': 'Bosque aleatorio',
      'razones_reglas': ['24 horas o más sin comer ni tomar agua'],
      'ranking': [
        {'nivel': 'normal', 'confianza': 0.6},
        {'nivel': 'prioritaria', 'confianza': 0.3},
      ],
      'proceso': [
        {'paso': 1, 'titulo': 'Modelo', 'detalle': 'predict_proba', 'ranking': []},
      ],
      'folio': 'MAS-0001',
      'plan_b': false,
      'recorrido': ['gateway', 'pedidos', 'recomendar'],
    });
    expect(r.nivel, 'prioritaria');
    expect(r.corregidoPorReglas, isTrue);
    expect(r.ranking, hasLength(2));
    expect(r.proceso.first.numero, 1);
    expect(r.registrada, isTrue);
    expect(r.planB, isFalse);
  });

  test('Recomendacion con plan B no trae ranking y queda urgente', () {
    final r = Recomendacion.fromJson({
      'nivel': 'urgente',
      'confianza': 0,
      'corregido_por_reglas': false,
      'folio': 'MAS-0002',
      'plan_b': true,
      'recorrido': ['gateway', 'pedidos', 'recomendar (sin respuesta)'],
    });
    expect(r.nivel, 'urgente');
    expect(r.planB, isTrue);
    expect(r.ranking, isEmpty);
    expect(r.proceso, isEmpty);
    expect(r.modeloNombre, isNull);
  });

  test('Solicitud lee el caso anidado', () {
    final s = Solicitud.fromJson({
      'folio': 'MAS-0003',
      'nivel': 'leve',
      'plan_b': false,
      'corregido_por_reglas': false,
      'motivo': '',
      'creado_en': '2026-12-10T10:00:00Z',
      'caso': {'especie': 'perro', 'sintoma': 'picazon', 'edad_meses': 36, 'horas_sintoma': 2},
    });
    expect(s.especie, 'perro');
    expect(s.horasSintoma, 2);
  });

  test('RespuestaAsistente traduce servicios y documentos sin repetir', () {
    final r = RespuestaAsistente.fromJson({
      'intencion': 'horarios_clinica',
      'respuesta': 'Abrimos de 9 a 14 los sábados.',
      'servicios': [
        {'servicio': 'recomendar', 'para': 'estado', 'ok': false},
      ],
      'fuentes': [
        {'documento': 'horarios_clinica.md'},
        {'documento': 'horarios_clinica.md'},
      ],
    });
    expect(r.origenes, hasLength(2));
    expect(r.origenes.first.texto, 'Servicio Recomendar: no respondió');
    expect(r.origenes.last.texto, 'Horarios de la clínica');
  });
}
