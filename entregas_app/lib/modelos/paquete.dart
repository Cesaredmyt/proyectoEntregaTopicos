class Paquete {
  final double distanciaKm;
  final double pesoKg;
  final double largoCm;
  final double anchoCm;
  final double altoCm;
  final double valorDeclaradoMxn;
  final int horaSalida;
  final bool fragil;
  final bool refrigerado;
  final String prioridad;
  final String zonaDestino;
  final String clima;
  final String trafico;

  const Paquete({
    required this.distanciaKm,
    required this.pesoKg,
    required this.largoCm,
    required this.anchoCm,
    required this.altoCm,
    required this.valorDeclaradoMxn,
    required this.horaSalida,
    required this.fragil,
    required this.refrigerado,
    required this.prioridad,
    required this.zonaDestino,
    required this.clima,
    required this.trafico,
  });

  // El volumen no se captura: se calcula igual que en la página del gateway.
  double get volumenL => largoCm * anchoCm * altoCm / 1000;

  Map<String, dynamic> toJson() => {
        'distancia_km': distanciaKm,
        'peso_kg': pesoKg,
        'largo_cm': largoCm,
        'ancho_cm': anchoCm,
        'alto_cm': altoCm,
        'volumen_l': volumenL,
        'fragil': fragil ? 1 : 0,
        'refrigerado': refrigerado ? 1 : 0,
        'valor_declarado_mxn': valorDeclaradoMxn,
        'prioridad': prioridad,
        'zona_destino': zonaDestino,
        'clima': clima,
        'hora_salida': horaSalida,
        'trafico': trafico,
      };
}
