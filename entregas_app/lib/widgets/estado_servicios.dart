import 'package:flutter/material.dart';

import '../tema.dart';

enum EstadoServicio { pendiente, revisando, ok, mal }

// Las pastillas «Pedidos» y «Recomendar» con su botón «Revisar servicios».
class EstadoServicios extends StatelessWidget {
  final Map<String, EstadoServicio> estados;
  final bool revisando;
  final VoidCallback alRevisar;

  const EstadoServicios({super.key, required this.estados, required this.revisando, required this.alRevisar});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Pastilla(texto: 'Pedidos', estado: estados['pedidos'] ?? EstadoServicio.pendiente),
        _Pastilla(texto: 'Recomendar', estado: estados['recomendar'] ?? EstadoServicio.pendiente),
        OutlinedButton.icon(
          onPressed: revisando ? null : alRevisar,
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('Revisar servicios'),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colores.fondo,
            foregroundColor: Colores.texto,
            side: const BorderSide(color: Colores.bordeFuerte),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontSize: 12.8, fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
      ],
    );
  }
}

class _Pastilla extends StatelessWidget {
  final String texto;
  final EstadoServicio estado;

  const _Pastilla({required this.texto, required this.estado});

  @override
  Widget build(BuildContext context) {
    final (fondo, borde, color) = switch (estado) {
      EstadoServicio.ok => (Colores.okFondo, Colores.okBorde, Colores.ok),
      EstadoServicio.mal => (Colores.errorFondo, Colores.errorBorde, Colores.error),
      _ => (Colores.seccion, Colores.borde, Colores.suave),
    };
    final punto = switch (estado) {
      EstadoServicio.ok => Colores.ok,
      EstadoServicio.mal => Colores.error,
      _ => Colores.bordeFuerte,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: fondo,
        border: Border.all(color: borde),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: punto, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Text(texto, style: TextStyle(fontSize: 12.8, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
