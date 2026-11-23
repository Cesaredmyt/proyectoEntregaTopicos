import 'package:flutter/material.dart';

import 'pantallas/crear_pedido.dart';
import 'tema.dart';

void main() {
  runApp(const AppEntregas());
}

class AppEntregas extends StatelessWidget {
  const AppEntregas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crear pedido',
      debugShowCheckedModeBanner: false,
      theme: crearTema(),
      home: const CrearPedido(),
    );
  }
}
