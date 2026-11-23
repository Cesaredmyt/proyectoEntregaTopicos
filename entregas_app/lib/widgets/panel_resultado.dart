import 'dart:convert';

import 'package:flutter/material.dart';

import '../modelos/pedido.dart';
import '../tema.dart';

String _mayuscula(String texto) => texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);

// Panel de la derecha: vacío al principio y con el pedido creado después.
class PanelResultado extends StatelessWidget {
  final Pedido? pedido;

  const PanelResultado({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    final pedido = this.pedido;
    if (pedido == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Center(
          child: Column(
            children: [
              Text('Aquí aparecerá tu pedido', style: TextStyle(fontSize: 14.4, fontWeight: FontWeight.w600)),
              SizedBox(height: 4),
              Text('Llena el formulario o prueba con un ejemplo.', style: TextStyle(fontSize: 14.4, color: Colores.suave)),
            ],
          ),
        ),
      );
    }

    final planB = pedido.planB;
    final aviso = planB ? Colores.aviso : Colores.texto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Insignia(planB: planB),
        const SizedBox(height: 11),
        const Text('Folio', style: TextStyle(fontSize: 12.5, color: Colores.suave)),
        Text(pedido.folio, style: const TextStyle(fontSize: 25.6, fontWeight: FontWeight.w700, letterSpacing: 1.3)),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: planB ? Colores.avisoFondo : Colores.fondo,
            border: Border.all(color: planB ? Colores.avisoBorde : Colores.bordeFuerte),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_mayuscula(pedido.medio), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              Text(
                pedido.minutos != null ? '${pedido.minutos} min · ${pedido.indicacion}' : 'Medio asignado por defecto',
                style: const TextStyle(fontSize: 13.6, color: Colores.suave),
              ),
            ],
          ),
        ),
        _Dato(etiqueta: 'Motivo: ', valor: pedido.motivo),
        if (pedido.modeloNombre != null) _Dato(etiqueta: 'Modelo usado: ', valor: pedido.modeloNombre!),
        if (planB || pedido.corregidoPorReglas)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: planB ? Colores.avisoFondo : Colores.fondo,
              border: Border(left: BorderSide(color: planB ? Colores.avisoBorde : Colores.bordeFuerte, width: 3)),
              borderRadius: const BorderRadius.only(topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
            ),
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 13.6, color: aviso),
                children: planB
                    ? const [
                        TextSpan(
                          text: 'El pedido se creó, pero sin la recomendación del modelo: el servicio Recomendar '
                              'no estuvo disponible y se usó el plan B.',
                        ),
                      ]
                    : [
                        const TextSpan(text: 'El modelo prefería '),
                        TextSpan(text: pedido.preferidoPorModelo, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const TextSpan(text: ', pero las reglas lo descartaron. El modelo sugiere, las reglas deciden.'),
                      ],
              ),
            ),
          ),
        if (pedido.recorrido.isNotEmpty) _Recorrido(pasos: ['navegador', ...pedido.recorrido]),
        if (pedido.ranking.isNotEmpty)
          _Detalle(
            titulo: 'Ranking del modelo',
            hijo: _Barras(ranking: pedido.ranking, descartados: pedido.descartados),
          ),
        if (pedido.proceso.isNotEmpty)
          _Detalle(titulo: 'Proceso paso a paso', hijo: _Proceso(pasos: pedido.proceso, descartados: pedido.descartados)),
        _Detalle(
          titulo: 'JSON completo',
          hijo: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colores.fondo,
              border: Border.all(color: Colores.borde),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SelectableText(
              const JsonEncoder.withIndent('  ').convert(pedido.crudo),
              style: const TextStyle(fontSize: 11.8, fontFamily: 'monospace'),
            ),
          ),
        ),
      ],
    );
  }
}

class _Insignia extends StatelessWidget {
  final bool planB;

  const _Insignia({required this.planB});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: planB ? Colores.avisoFondo : Colores.okFondo,
        border: Border.all(color: planB ? Colores.avisoBorde : Colores.okBorde),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        planB ? 'Creado con plan B' : 'Pedido creado',
        style: TextStyle(fontSize: 11.8, fontWeight: FontWeight.w600, color: planB ? Colores.aviso : Colores.ok),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _Dato({required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 14),
          children: [
            TextSpan(text: etiqueta, style: const TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: valor),
          ],
        ),
      ),
    );
  }
}

class _Recorrido extends StatelessWidget {
  final List<String> pasos;

  const _Recorrido({required this.pasos});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < pasos.length; i++) ...[
            if (i > 0) const Text('→', style: TextStyle(fontSize: 12.5, color: Colores.suave)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Colores.fondo,
                border: Border.all(color: pasos[i].contains('sin respuesta') ? Colores.error : Colores.bordeFuerte),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _mayuscula(pasos[i]),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: pasos[i].contains('sin respuesta') ? Colores.error : Colores.texto,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Sección que se abre y se cierra, con una línea arriba (como <details> en HTML).
class _Detalle extends StatelessWidget {
  final String titulo;
  final Widget hijo;

  const _Detalle({required this.titulo, required this.hijo});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 11),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colores.bordeFuerte))),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 8),
          expandedAlignment: Alignment.centerLeft,
          title: Text(titulo, style: const TextStyle(fontSize: 13.6, fontWeight: FontWeight.w500)),
          children: [hijo],
        ),
      ),
    );
  }
}

class _Barras extends StatelessWidget {
  final List<ItemRanking> ranking;
  final Set<String> descartados;

  const _Barras({required this.ranking, required this.descartados});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in ranking)
          Opacity(
            opacity: descartados.contains(item.medio) ? 0.6 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 88,
                    child: Text(
                      item.medio,
                      style: TextStyle(
                        fontSize: 12.5,
                        decoration: descartados.contains(item.medio) ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: item.confianza,
                        minHeight: 7,
                        backgroundColor: Colores.borde,
                        color: descartados.contains(item.medio) ? Colores.error : Colores.acento,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${(item.confianza * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 12.5, color: Colores.suave),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Proceso extends StatelessWidget {
  final List<PasoProceso> pasos;
  final Set<String> descartados;

  const _Proceso({required this.pasos, required this.descartados});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final paso in pasos)
          Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colores.fondo,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colores.bordeFuerte),
                  ),
                  child: Text('${paso.numero}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(paso.titulo, style: const TextStyle(fontSize: 13.6, fontWeight: FontWeight.w600)),
                      Text(paso.detalle, style: const TextStyle(fontSize: 13.3, color: Colores.suave)),
                      if (paso.ranking.isNotEmpty) _Barras(ranking: paso.ranking, descartados: descartados),
                      for (final d in paso.descartados)
                        Text(
                          '• ${d.medio} (${(d.confianza * 100).round()}%): ${d.razon}',
                          style: const TextStyle(fontSize: 13.3, color: Colores.error),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
