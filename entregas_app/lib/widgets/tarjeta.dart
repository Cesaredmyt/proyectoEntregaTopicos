import 'package:flutter/material.dart';

import '../tema.dart';

// Bloque con fondo propio. Con "numero" y "titulo" lleva el encabezado con el círculo negro.
class Tarjeta extends StatelessWidget {
  final int? numero;
  final String? titulo;
  final Widget child;

  const Tarjeta({super.key, this.numero, this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: BoxDecoration(
        color: Colores.seccion,
        border: Border.all(color: Colores.borde),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titulo != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.only(bottom: 14),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colores.bordeFuerte))),
              child: Row(
                children: [
                  Container(
                    width: 23,
                    height: 23,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: Colores.acento, shape: BoxShape.circle),
                    child: Text('$numero', style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 10),
                  Text(titulo!, style: const TextStyle(fontSize: 15.7, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          child,
        ],
      ),
    );
  }
}
