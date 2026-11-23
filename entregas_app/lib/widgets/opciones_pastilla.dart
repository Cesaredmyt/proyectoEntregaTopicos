import 'package:flutter/material.dart';

import '../tema.dart';

// Opciones en forma de pastilla (como los radios de la página). Solo se puede elegir una.
class OpcionesPastilla extends StatelessWidget {
  final String etiqueta;
  final Map<String, String> opciones; // valor → texto que se ve
  final String? valor;
  final bool mostrarError;
  final ValueChanged<String> alCambiar;

  const OpcionesPastilla({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.valor,
    required this.mostrarError,
    required this.alCambiar,
  });

  @override
  Widget build(BuildContext context) {
    final conError = mostrarError && valor == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final opcion in opciones.entries)
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => alCambiar(opcion.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: valor == opcion.key ? Colores.acento : Colores.fondo,
                    border: Border.all(color: conError ? Colores.error : (valor == opcion.key ? Colores.acento : Colores.bordeFuerte)),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    opcion.value,
                    style: TextStyle(
                      fontSize: 13.6,
                      fontWeight: FontWeight.w500,
                      color: valor == opcion.key ? Colors.white : Colores.texto,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (conError)
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Text('Elige una opción.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colores.error)),
          ),
      ],
    );
  }
}
