import 'package:flutter/material.dart';

import '../modelos/paquete.dart';
import '../modelos/pedido.dart';
import '../servicios/api_pedidos.dart';
import '../tema.dart';
import '../widgets/campo_numero.dart';
import '../widgets/estado_servicios.dart';
import '../widgets/interruptor_tarjeta.dart';
import '../widgets/opciones_pastilla.dart';
import '../widgets/panel_resultado.dart';
import '../widgets/rejilla.dart';
import '../widgets/tarjeta.dart';
import '../widgets/tarjeta_modelo.dart';

const _modelos = {
  'arbol': ('Árbol de decisión', 'Un conjunto de preguntas. Rápido y fácil de explicar.'),
  'bosque': ('Random Forest', 'Muchos árboles que votan. Más pesado.'),
  'red': ('Red neuronal', 'Aprende patrones por capas.'),
};
const _prioridades = {'normal': 'Normal', 'express': 'Exprés', 'mismo_dia': 'Mismo día'};
const _zonas = {'centro': 'Centro', 'residencial': 'Residencial', 'periferia': 'Periferia', 'rural': 'Rural'};
const _climas = {'despejado': 'Despejado', 'lluvia': 'Lluvia', 'viento_fuerte': 'Viento fuerte'};
const _traficos = {'bajo': 'Bajo', 'medio': 'Medio', 'alto': 'Alto'};

// Los mismos dos ejemplos que trae la página del gateway.
const _ejemploNoche = (
  distancia: '12.64', peso: '0.31', largo: '11.7', ancho: '7.6', alto: '10.6', valor: '4603', hora: '3',
  prioridad: 'mismo_dia', zona: 'periferia', clima: 'despejado', trafico: 'medio',
);
const _ejemploTarde = (
  distancia: '8.95', peso: '0.54', largo: '17.3', ancho: '10.7', alto: '15', valor: '789', hora: '16',
  prioridad: 'normal', zona: 'periferia', clima: 'despejado', trafico: 'medio',
);

class CrearPedido extends StatefulWidget {
  const CrearPedido({super.key});

  @override
  State<CrearPedido> createState() => _CrearPedidoState();
}

class _CrearPedidoState extends State<CrearPedido> {
  final _clave = GlobalKey<FormState>();
  final _distancia = TextEditingController();
  final _peso = TextEditingController();
  final _largo = TextEditingController();
  final _ancho = TextEditingController();
  final _alto = TextEditingController();
  final _valor = TextEditingController();
  final _hora = TextEditingController();

  String _modelo = 'arbol';
  String? _prioridad;
  String? _zona;
  String? _clima;
  String? _trafico;
  bool _fragil = false;
  bool _refrigerado = false;
  bool _intentado = false;
  bool _cargando = false;
  Pedido? _pedido;

  final Map<String, bool> _modeloListo = {for (final id in _modelos.keys) id: true};
  Map<String, EstadoServicio> _servicios = {};
  bool _revisando = false;

  @override
  void initState() {
    super.initState();
    _revisarServicios();
  }

  @override
  void dispose() {
    for (final control in [_distancia, _peso, _largo, _ancho, _alto, _valor, _hora]) {
      control.dispose();
    }
    super.dispose();
  }

  // ---------- Servicios ----------

  Future<Map<String, dynamic>?> _salud(String servicio) async {
    try {
      return await pedirSalud(servicio);
    } on ErrorApi {
      return null;
    }
  }

  Future<void> _revisarServicios({bool avisar = false}) async {
    setState(() {
      _revisando = true;
      _servicios = {'pedidos': EstadoServicio.revisando, 'recomendar': EstadoServicio.revisando};
    });
    final pedidos = _salud('pedidos');
    final recomendar = _salud('recomendar');
    await Future<void>.delayed(const Duration(milliseconds: 700)); // para que se alcance a ver que revisa
    final saludPedidos = await pedidos;
    final saludRecomendar = await recomendar;
    if (!mounted) return;

    setState(() {
      _revisando = false;
      _servicios = {
        'pedidos': saludPedidos != null ? EstadoServicio.ok : EstadoServicio.mal,
        'recomendar': saludRecomendar != null ? EstadoServicio.ok : EstadoServicio.mal,
      };
      // El selector se ajusta a los modelos que recomendar tiene instalados.
      for (final modelo in (saludRecomendar?['modelos'] as List<dynamic>? ?? [])) {
        final datos = modelo as Map<String, dynamic>;
        _modeloListo[datos['id'] as String] = datos['listo'] as bool;
      }
      if (_modeloListo[_modelo] == false) _modelo = 'arbol';
    });

    if (avisar) {
      final caidos = [
        if (saludPedidos == null) 'Pedidos',
        if (saludRecomendar == null) 'Recomendar',
      ];
      _aviso(caidos.isEmpty ? 'Los dos servicios responden' : 'No responde: ${caidos.join(' y ')}', ok: caidos.isEmpty);
    }
  }

  // ---------- Avisos ----------

  void _aviso(String texto, {bool ok = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colores.fondo,
        width: 360,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colores.borde)),
        content: Row(
          children: [
            Icon(ok ? Icons.check_circle : Icons.warning_amber_rounded, color: ok ? Colores.ok : Colores.aviso),
            const SizedBox(width: 10),
            Expanded(child: Text(texto, style: const TextStyle(color: Colores.texto))),
          ],
        ),
      ),
    );
  }

  Future<void> _modal(IconData icono, Color color, String titulo, String texto) {
    return showDialog<void>(
      context: context,
      builder: (contexto) => AlertDialog(
        icon: Icon(icono, color: color, size: 44),
        title: Text(titulo, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        content: Text(texto, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(contexto),
            style: FilledButton.styleFrom(
              backgroundColor: Colores.acento,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _mostrarCarga() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text('Creando el pedido…', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Consultando al modelo'),
              SizedBox(height: 16),
              CircularProgressIndicator(color: Colores.acento),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Formulario ----------

  void _llenar(({String distancia, String peso, String largo, String ancho, String alto, String valor, String hora,
      String prioridad, String zona, String clima, String trafico}) ejemplo) {
    setState(() {
      _distancia.text = ejemplo.distancia;
      _peso.text = ejemplo.peso;
      _largo.text = ejemplo.largo;
      _ancho.text = ejemplo.ancho;
      _alto.text = ejemplo.alto;
      _valor.text = ejemplo.valor;
      _hora.text = ejemplo.hora;
      _prioridad = ejemplo.prioridad;
      _zona = ejemplo.zona;
      _clima = ejemplo.clima;
      _trafico = ejemplo.trafico;
      _fragil = false;
      _refrigerado = false;
    });
    _clave.currentState?.validate();
  }

  void _limpiar() {
    for (final control in [_distancia, _peso, _largo, _ancho, _alto, _valor, _hora]) {
      control.clear();
    }
    _clave.currentState?.reset();
    setState(() {
      _modelo = 'arbol';
      _prioridad = _zona = _clima = _trafico = null;
      _fragil = _refrigerado = false;
      _intentado = false;
      _pedido = null;
    });
  }

  double _numero(TextEditingController control) => double.parse(control.text.trim().replaceAll(',', '.'));

  Paquete _armarPaquete() => Paquete(
        distanciaKm: _numero(_distancia),
        pesoKg: _numero(_peso),
        largoCm: _numero(_largo),
        anchoCm: _numero(_ancho),
        altoCm: _numero(_alto),
        valorDeclaradoMxn: _numero(_valor),
        horaSalida: _numero(_hora).toInt(),
        fragil: _fragil,
        refrigerado: _refrigerado,
        prioridad: _prioridad!,
        zonaDestino: _zona!,
        clima: _clima!,
        trafico: _trafico!,
      );

  Future<void> _crear() async {
    setState(() => _intentado = true);
    final camposBien = _clave.currentState!.validate();
    final opcionesBien = _prioridad != null && _zona != null && _clima != null && _trafico != null;
    if (!camposBien || !opcionesBien) {
      _aviso('Faltan datos por corregir', ok: false);
      return;
    }

    setState(() => _cargando = true);
    _mostrarCarga();
    try {
      final pedido = await crearPedido(_armarPaquete(), _modelo);
      if (!mounted) return;
      Navigator.pop(context); // cierra la ventana de carga
      setState(() => _pedido = pedido);
      if (pedido.planB) {
        await _modal(Icons.warning_amber_rounded, Colores.aviso, 'Pedido creado con plan B',
            'El servicio Recomendar no respondió, así que se asignó ${pedido.medio} por defecto. Folio ${pedido.folio}.');
      } else {
        _aviso('Pedido ${pedido.folio} creado');
      }
    } on ErrorApi catch (error) {
      if (!mounted) return;
      Navigator.pop(context);
      await _modal(Icons.error_outline, Colores.error, 'No se creó el pedido', error.mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // ---------- Pantalla ----------

  Widget _encabezado() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.only(bottom: 18),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colores.borde))),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          const Text('Crear pedido', style: TextStyle(fontSize: 20.8, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
          EstadoServicios(
            estados: _servicios,
            revisando: _revisando,
            alRevisar: () => _revisarServicios(avisar: true),
          ),
        ],
      ),
    );
  }

  Widget _formulario() {
    final volumen = ListenableBuilder(
      listenable: Listenable.merge([_largo, _ancho, _alto]),
      builder: (context, _) {
        final largo = double.tryParse(_largo.text.replaceAll(',', '.')) ?? 0;
        final ancho = double.tryParse(_ancho.text.replaceAll(',', '.')) ?? 0;
        final alto = double.tryParse(_alto.text.replaceAll(',', '.')) ?? 0;
        final litros = largo > 0 && ancho > 0 && alto > 0 ? '${(largo * ancho * alto / 1000 * 100).round() / 100} L ' : '— ';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Volumen', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFEFEFF1),
                border: Border.all(color: Colores.bordeFuerte),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 14.7, fontWeight: FontWeight.w600),
                  children: [
                    TextSpan(text: litros),
                    const TextSpan(
                      text: 'se calcula solo',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, color: Colores.suave),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Text('Largo × ancho × alto ÷ 1000.', style: TextStyle(fontSize: 12, color: Colores.suave)),
            ),
          ],
        );
      },
    );

    final hora = ListenableBuilder(
      listenable: _hora,
      builder: (context, _) {
        final numero = int.tryParse(_hora.text.trim());
        final ayuda = numero != null && numero >= 0 && numero <= 23
            ? 'Sale a las ${numero.toString().padLeft(2, '0')}:00.'
            : 'Un número de 0 a 23.';
        return CampoNumero(
          control: _hora,
          etiqueta: 'Hora de salida',
          nombre: 'La hora',
          ejemplo: '14',
          unidad: 'h',
          ayuda: ayuda,
          minimo: 0,
          maximo: 23,
          entero: true,
        );
      },
    );

    return Form(
      key: _clave,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Probar con un ejemplo:', style: TextStyle(fontSize: 13.1, color: Colores.suave)),
                _BotonSecundario(
                  texto: 'Ejemplo: noche (descarta dron)',
                  alTocar: () {
                    _llenar(_ejemploNoche);
                    _crear();
                  },
                ),
                _BotonSecundario(
                  texto: 'Ejemplo: tarde (dron)',
                  alTocar: () {
                    _llenar(_ejemploTarde);
                    _crear();
                  },
                ),
                TextButton(
                  onPressed: _limpiar,
                  style: TextButton.styleFrom(foregroundColor: Colores.texto, textStyle: const TextStyle(fontSize: 13, decoration: TextDecoration.underline)),
                  child: const Text('Limpiar formulario'),
                ),
              ],
            ),
          ),
          Tarjeta(
            numero: 1,
            titulo: '¿Qué modelo decide?',
            child: Rejilla(
              anchoMinimo: 150,
              espacio: 10,
              hijos: [
                for (final modelo in _modelos.entries)
                  TarjetaModelo(
                    nombre: modelo.value.$1,
                    descripcion: modelo.value.$2,
                    elegido: _modelo == modelo.key,
                    habilitado: _modeloListo[modelo.key] ?? true,
                    alTocar: () => setState(() => _modelo = modelo.key),
                  ),
              ],
            ),
          ),
          Tarjeta(
            numero: 2,
            titulo: 'El paquete',
            child: Column(
              children: [
                Rejilla(
                  anchoMinimo: 190,
                  hijos: [
                    CampoNumero(
                      control: _distancia, etiqueta: 'Distancia al destino', nombre: 'La distancia', ejemplo: '12.5',
                      unidad: 'km', ayuda: 'Distancia por calle, no en línea recta.', minimo: 0.1, maximo: 1000,
                    ),
                    CampoNumero(
                      control: _peso, etiqueta: 'Peso', nombre: 'El peso', ejemplo: '0.5',
                      unidad: 'kg', ayuda: 'Con todo y empaque.', minimo: 0.01, maximo: 1000,
                    ),
                    CampoNumero(
                      control: _largo, etiqueta: 'Largo', nombre: 'El largo', ejemplo: '20',
                      unidad: 'cm', minimo: 1, maximo: 500,
                    ),
                    CampoNumero(
                      control: _ancho, etiqueta: 'Ancho', nombre: 'El ancho', ejemplo: '15',
                      unidad: 'cm', minimo: 1, maximo: 500,
                    ),
                    CampoNumero(
                      control: _alto, etiqueta: 'Alto', nombre: 'El alto', ejemplo: '10',
                      unidad: 'cm', minimo: 1, maximo: 500,
                    ),
                    volumen,
                    CampoNumero(
                      control: _valor, etiqueta: 'Valor declarado', nombre: 'El valor', ejemplo: '800',
                      unidad: 'MXN', ayuda: 'Lo que vale el contenido.', minimo: 0, maximo: 1000000,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Rejilla(
                  anchoMinimo: 220,
                  espacio: 12,
                  hijos: [
                    InterruptorTarjeta(
                      titulo: 'Frágil',
                      descripcion: 'El contenido se puede romper.',
                      valor: _fragil,
                      alCambiar: (valor) => setState(() => _fragil = valor),
                    ),
                    InterruptorTarjeta(
                      titulo: 'Refrigerado',
                      descripcion: 'Necesita cadena de frío.',
                      valor: _refrigerado,
                      alCambiar: (valor) => setState(() => _refrigerado = valor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Tarjeta(
            numero: 3,
            titulo: 'El envío',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Rejilla(anchoMinimo: 190, hijos: [hora]),
                const SizedBox(height: 16),
                OpcionesPastilla(
                  etiqueta: 'Prioridad', opciones: _prioridades, valor: _prioridad, mostrarError: _intentado,
                  alCambiar: (valor) => setState(() => _prioridad = valor),
                ),
                const SizedBox(height: 16),
                OpcionesPastilla(
                  etiqueta: 'Zona del destino', opciones: _zonas, valor: _zona, mostrarError: _intentado,
                  alCambiar: (valor) => setState(() => _zona = valor),
                ),
                const SizedBox(height: 16),
                OpcionesPastilla(
                  etiqueta: 'Clima', opciones: _climas, valor: _clima, mostrarError: _intentado,
                  alCambiar: (valor) => setState(() => _clima = valor),
                ),
                const SizedBox(height: 16),
                OpcionesPastilla(
                  etiqueta: 'Tráfico', opciones: _traficos, valor: _trafico, mostrarError: _intentado,
                  alCambiar: (valor) => setState(() => _trafico = valor),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _cargando ? null : _crear,
              style: FilledButton.styleFrom(
                backgroundColor: Colores.acento,
                padding: const EdgeInsets.symmetric(vertical: 18),
                textStyle: const TextStyle(fontSize: 15.2, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Crear pedido'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    final chico = ancho <= 640;
    final dosColumnas = ancho >= 980;
    final panel = Tarjeta(child: PanelResultado(pedido: _pedido));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.all(chico ? 12 : 28),
                padding: EdgeInsets.all(chico ? 16 : 28),
                decoration: BoxDecoration(
                  color: Colores.fondo,
                  border: Border.all(color: Colores.borde),
                  borderRadius: BorderRadius.circular(chico ? 16 : 22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0A000000), blurRadius: 2, offset: Offset(0, 1)),
                    BoxShadow(color: Color(0x12000000), blurRadius: 40, offset: Offset(0, 16)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _encabezado(),
                    if (dosColumnas)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 115, child: _formulario()),
                          const SizedBox(width: 24),
                          Expanded(flex: 85, child: panel),
                        ],
                      )
                    else ...[
                      _formulario(),
                      panel,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonSecundario extends StatelessWidget {
  final String texto;
  final VoidCallback alTocar;

  const _BotonSecundario({required this.texto, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: alTocar,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colores.fondo,
        foregroundColor: Colores.texto,
        side: const BorderSide(color: Colores.bordeFuerte),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 13.6, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      child: Text(texto),
    );
  }
}
