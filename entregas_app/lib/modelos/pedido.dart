class ItemRanking {
  final String medio;
  final double confianza;

  const ItemRanking({required this.medio, required this.confianza});

  factory ItemRanking.fromJson(Map<String, dynamic> json) => ItemRanking(
        medio: json['medio'] as String,
        confianza: (json['confianza'] as num).toDouble(),
      );
}

class Descartado {
  final String medio;
  final double confianza;
  final String razon;

  const Descartado({required this.medio, required this.confianza, required this.razon});

  factory Descartado.fromJson(Map<String, dynamic> json) => Descartado(
        medio: json['medio'] as String,
        confianza: (json['confianza'] as num).toDouble(),
        razon: json['razon'] as String,
      );
}

// Un paso del "Proceso paso a paso" que devuelve el servicio recomendar.
class PasoProceso {
  final int numero;
  final String titulo;
  final String detalle;
  final List<ItemRanking> ranking;
  final List<Descartado> descartados;

  const PasoProceso({
    required this.numero,
    required this.titulo,
    required this.detalle,
    required this.ranking,
    required this.descartados,
  });

  factory PasoProceso.fromJson(Map<String, dynamic> json) => PasoProceso(
        numero: json['paso'] as int,
        titulo: json['titulo'] as String,
        detalle: json['detalle'] as String,
        ranking: (json['ranking'] as List<dynamic>? ?? [])
            .map((item) => ItemRanking.fromJson(item as Map<String, dynamic>))
            .toList(),
        descartados: (json['descartados'] as List<dynamic>? ?? [])
            .map((item) => Descartado.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class Pedido {
  final String folio;
  final String medio;
  final String motivo;
  final bool planB;
  final bool corregidoPorReglas;
  final String? modeloNombre;
  final String? preferidoPorModelo;
  final int? minutos;
  final String? indicacion;
  final List<ItemRanking> ranking;
  final Set<String> descartados;
  final List<String> recorrido;
  final List<PasoProceso> proceso;
  final Map<String, dynamic> crudo;

  const Pedido({
    required this.folio,
    required this.medio,
    required this.motivo,
    required this.planB,
    required this.corregidoPorReglas,
    required this.modeloNombre,
    required this.preferidoPorModelo,
    required this.minutos,
    required this.indicacion,
    required this.ranking,
    required this.descartados,
    required this.recorrido,
    required this.proceso,
    required this.crudo,
  });

  // Con plan B (503) la respuesta no trae plan, ranking, proceso ni modelo: esos campos quedan vacíos.
  factory Pedido.fromJson(Map<String, dynamic> json) {
    final plan = json['plan'] as Map<String, dynamic>?;
    return Pedido(
      folio: json['folio'] as String,
      medio: json['medio'] as String,
      motivo: json['motivo'] as String,
      planB: json['plan_b'] as bool? ?? false,
      corregidoPorReglas: json['corregido_por_reglas'] as bool? ?? false,
      modeloNombre: json['modelo_nombre'] as String?,
      preferidoPorModelo: json['preferido_por_modelo'] as String?,
      minutos: plan?['minutos'] as int?,
      indicacion: plan?['indicacion'] as String?,
      ranking: (json['ranking'] as List<dynamic>? ?? [])
          .map((item) => ItemRanking.fromJson(item as Map<String, dynamic>))
          .toList(),
      descartados: (json['descartados'] as List<dynamic>? ?? [])
          .map((item) => (item as Map<String, dynamic>)['medio'] as String)
          .toSet(),
      recorrido: (json['recorrido'] as List<dynamic>? ?? []).map((item) => item as String).toList(),
      proceso: (json['proceso'] as List<dynamic>? ?? [])
          .map((item) => PasoProceso.fromJson(item as Map<String, dynamic>))
          .toList(),
      crudo: json,
    );
  }
}
