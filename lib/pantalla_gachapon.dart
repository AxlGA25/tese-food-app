import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colores.dart';
import 'catalogo_patos.dart';

export 'catalogo_patos.dart';

// ═════════════════════ CONFIGURACIÓN DE CAJAS DE SUMINISTROS ═════════════════════

class CajaSuministro {
  final String id;
  final String nombre;
  final String subtitulo;
  final String emoji;
  final int costo;
  final Color colorPrimario;
  final Color colorSecundario;
  final UniversoPato? universo;
  final bool soloNoComunes;
  final Rareza rarezaGarantizadaX5;
  final Map<Rareza, double> pesosRareza;

  const CajaSuministro({
    required this.id,
    required this.nombre,
    required this.subtitulo,
    required this.emoji,
    required this.costo,
    required this.colorPrimario,
    required this.colorSecundario,
    this.universo,
    this.soloNoComunes = false,
    required this.rarezaGarantizadaX5,
    required this.pesosRareza,
  });

  int get reembolsoRepetido => (costo * 0.60).round();
}

const Map<Rareza, double> _pesosEstandar = {
  Rareza.comun: 41.0,
  Rareza.rara: 28.0,
  Rareza.epica: 17.0,
  Rareza.mitica: 9.9,
  Rareza.legendaria: 4.09,
  Rareza.jackpot: 0.01,
};

const Map<Rareza, double> _pesosTematica = {
  Rareza.comun: 26.0,
  Rareza.rara: 32.0,
  Rareza.epica: 23.0,
  Rareza.mitica: 12.5,
  Rareza.legendaria: 6.48,
  Rareza.jackpot: 0.02,
};

const Map<Rareza, double> _pesosVip = {
  Rareza.comun: 0.0,
  Rareza.rara: 35.0,
  Rareza.epica: 32.0,
  Rareza.mitica: 20.0,
  Rareza.legendaria: 12.95,
  Rareza.jackpot: 0.05,
};

const List<CajaSuministro> _catalogoCajas = [
  CajaSuministro(
    id: 'estandar',
    nombre: 'Suministro Multiverso',
    subtitulo: 'Todos los universos activos',
    emoji: '📦',
    costo: 50,
    colorPrimario: Color(0xFFFFB800),
    colorSecundario: Color(0xFF7C3AED),
    universo: null,
    rarezaGarantizadaX5: Rareza.rara,
    pesosRareza: _pesosEstandar,
  ),
  CajaSuministro(
    id: 'tese',
    nombre: 'Caja Carreras TESE',
    subtitulo: 'Solo patitos del campus',
    emoji: '🎓',
    costo: 80,
    colorPrimario: Color(0xFF00E5A3),
    colorSecundario: Color(0xFF047857),
    universo: UniversoPato.tese,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosTematica,
  ),
  CajaSuministro(
    id: 'marvel',
    nombre: 'Caja Héroes & Cómics',
    subtitulo: 'Spidey, Iron-Pato, Venom y más',
    emoji: '🕷️',
    costo: 80,
    colorPrimario: Color(0xFFFF3864),
    colorSecundario: Color(0xFF991B1B),
    universo: UniversoPato.marvel,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosTematica,
  ),
  CajaSuministro(
    id: 'leyendas',
    nombre: 'Caja Anime & Ídolos',
    subtitulo: 'Bocchi, Gojo, Saiyajin, Insulini',
    emoji: '🎸',
    costo: 80,
    colorPrimario: Color(0xFFFF8C00),
    colorSecundario: Color(0xFF9A3412),
    universo: UniversoPato.leyendas,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosTematica,
  ),
  CajaSuministro(
    id: 'temporal',
    nombre: 'Caja de Temporada',
    subtitulo: 'Skins exclusivas del evento activo',
    emoji: '🎄',
    costo: 80,
    colorPrimario: Color(0xFFFF4D8D),
    colorSecundario: Color(0xFFDC2626),
    universo: UniversoPato.temporal,
    rarezaGarantizadaX5: Rareza.mitica,
    pesosRareza: _pesosTematica,
  ),
  CajaSuministro(
    id: 'vip',
    nombre: 'Suministro VIP Dorado',
    subtitulo: '0% Comunes · 5x prob. Jackpot',
    emoji: '👑',
    costo: 150,
    colorPrimario: Color(0xFFFFD700),
    colorSecundario: Color(0xFFB45309),
    universo: null,
    soloNoComunes: true,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosVip,
  ),
];

class _ResultadoTirada {
  final PatoSkin skin;
  final bool esNuevo;
  final int vecesTotal;
  final int puntosReembolso;
  bool revelado;

  _ResultadoTirada({
    required this.skin,
    required this.esNuevo,
    required this.vecesTotal,
    required this.puntosReembolso,
    this.revelado = false,
  });
}

// ═════════════════════ CAJA SUPPLY DROP Y EFECTOS VISUALES ═════════════════════

class _PintorCajaSuministro extends CustomPainter {
  final double energia;
  final Color colorAcento;
  final Color colorSecundario;

  const _PintorCajaSuministro(
    this.energia,
    this.colorAcento,
    this.colorSecundario,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cuerpoRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.84, h * 0.78),
      const Radius.circular(22),
    );

    // Base metálica con degradado táctico
    canvas.drawRRect(
      cuerpoRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF312257),
            const Color(0xFF1B1038),
            colorSecundario.withValues(alpha: 0.75),
          ],
        ).createShader(cuerpoRect.outerRect),
    );

    // Tapa superior de la caja (se levanta ligeramente con la energía)
    final desplazamientoTapa = -energia * 12;
    final tapaRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        w * 0.05,
        h * 0.10 + desplazamientoTapa,
        w * 0.90,
        h * 0.24,
      ),
      const Radius.circular(16),
    );

    // Resplandor saliendo por la rendija al abrirse
    if (energia > 0.05) {
      final rendija = Rect.fromLTWH(
        w * 0.10,
        h * 0.30 + desplazamientoTapa * 0.4,
        w * 0.80,
        14 + energia * 18,
      );
      canvas.drawRect(
        rendija,
        Paint()
          ..color = colorAcento.withValues(
            alpha: (0.45 + energia * 0.55).clamp(0, 1),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 + energia * 14),
      );
    }

    canvas.drawRRect(
      tapaRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorAcento.withValues(alpha: 0.95), colorSecundario],
        ).createShader(tapaRect.outerRect),
    );

    // Refuerzos metálicos en esquinas
    final borde =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..color = colorAcento.withValues(alpha: 0.85);
    canvas.drawRRect(cuerpoRect, borde);
    canvas.drawRRect(
      tapaRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: 0.7),
    );

    // Bandas laterales de suministro
    final bandaPaint = Paint()..color = colorAcento.withValues(alpha: 0.25);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.40, w * 0.12, h * 0.44),
        const Radius.circular(6),
      ),
      bandaPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.72, h * 0.40, w * 0.12, h * 0.44),
        const Radius.circular(6),
      ),
      bandaPaint,
    );

    // Seguro central brillante
    final centroSeguro = Offset(w * 0.5, h * 0.35 + desplazamientoTapa * 0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: centroSeguro,
          width: w * 0.26,
          height: h * 0.13,
        ),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF150A30),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: centroSeguro,
          width: w * 0.20,
          height: h * 0.08,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = colorAcento,
    );

    // Núcleo energético inferior
    final centroNucleo = Offset(w * 0.5, h * 0.64);
    canvas.drawCircle(
      centroNucleo,
      w * 0.17,
      Paint()
        ..color = colorAcento.withValues(alpha: 0.22 + energia * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      centroNucleo,
      w * 0.14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = colorAcento,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorCajaSuministro oldDelegate) =>
      oldDelegate.energia != energia ||
      oldDelegate.colorAcento != colorAcento ||
      oldDelegate.colorSecundario != colorSecundario;
}

class _PintorRayos extends CustomPainter {
  final Color color;
  final double t;
  const _PintorRayos(this.color, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radio = size.width;
    const n = 12;
    final pintura = Paint()..color = color.withValues(alpha: 0.22);
    for (var i = 0; i < n; i++) {
      final a0 = t * 2 * math.pi + i * (2 * math.pi / n);
      final a1 = a0 + math.pi / n;
      final rayo =
          Path()
            ..moveTo(c.dx, c.dy)
            ..lineTo(c.dx + radio * math.cos(a0), c.dy + radio * math.sin(a0))
            ..lineTo(c.dx + radio * math.cos(a1), c.dy + radio * math.sin(a1))
            ..close();
      canvas.drawPath(rayo, pintura);
    }
    canvas.drawCircle(
      c,
      150,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.6), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: 150)),
    );
  }

  @override
  bool shouldRepaint(covariant _PintorRayos oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}

class _PintorParticulasFondo extends CustomPainter {
  final double t;
  final Color color;
  const _PintorParticulasFondo(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 18; i++) {
      final dx = ((i * 73) % 100) / 100 * size.width;
      final progreso = ((t + i * 0.13) % 1.0);
      final dy = size.height * (1.0 - progreso);
      final radio = 1.5 + (i % 4) * 1.2;
      final opacidad = math.sin(progreso * math.pi) * 0.45;
      canvas.drawCircle(
        Offset(dx, dy),
        radio,
        Paint()
          ..color = (i.isEven ? color : Colors.white).withValues(
            alpha: opacidad,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PintorParticulasFondo oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}

// ═══════════════════════ TARJETAS (RULETA Y COLECCIÓN) ═══════════════════════

class _TarjetaCinta extends StatelessWidget {
  final PatoSkin skin;
  final Animation<double> reloj;
  final bool activa;
  const _TarjetaCinta({
    required this.skin,
    required this.reloj,
    required this.activa,
  });

  @override
  Widget build(BuildContext context) {
    final color = skin.rareza.color;
    return AnimatedScale(
      scale: activa ? 1.09 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF2B195C), color.withValues(alpha: 0.45)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withValues(alpha: activa ? 1 : 0.6),
            width: activa ? 2.8 : 1.5,
          ),
          boxShadow:
              activa
                  ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.85),
                      blurRadius: 18,
                    ),
                  ]
                  : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            PatoVista(skin: skin, reloj: reloj, tamano: 84),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                skin.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CeldaColeccion extends StatelessWidget {
  final PatoSkin skin;
  final int cantidad;
  final Animation<double> reloj;
  final VoidCallback onTap;

  const _CeldaColeccion({
    required this.skin,
    required this.cantidad,
    required this.reloj,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tiene = cantidad > 0;
    final color = skin.rareza.color;
    final pato = PatoVista(skin: skin, reloj: reloj, tamano: 96);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: tiene ? 0.12 : 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: tiene ? color : Colors.white12,
            width: tiene ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: FittedBox(
                      child:
                          tiene
                              ? pato
                              : ColorFiltered(
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF12092B),
                                  BlendMode.srcIn,
                                ),
                                child: pato,
                              ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Text(
                      skin.universo.emoji,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  if (cantidad > 1)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'x$cantidad',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF1A0F3B),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              tiene ? skin.nombre : '???',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              skin.rareza.nombre,
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════ LA PANTALLA ARCADE ═════════════════════════════

enum _Fase { reposo, abriendo, girando, revelado, reveladoMultiple }

class PantallaGachapon extends StatefulWidget {
  final int puntos;
  final int costoTirada;
  final Map<String, int> coleccionInicial;
  final ValueChanged<int>? onPuntosCambian;
  final void Function(PatoSkin pato, int veces)? onPatoObtenido;
  final void Function(
    int gastoNeto,
    Map<String, int> coleccionActualizada,
    PatoSkin? nuevoParaEquipar,
  )?
  onTiradaCompletada;

  const PantallaGachapon({
    super.key,
    required this.puntos,
    this.costoTirada = 50,
    this.coleccionInicial = const {},
    this.onPuntosCambian,
    this.onPatoObtenido,
    this.onTiradaCompletada,
  });

  @override
  State<PantallaGachapon> createState() => _PantallaGachaponState();
}

class _PantallaGachaponState extends State<PantallaGachapon>
    with TickerProviderStateMixin {
  static const double _anchoItem = 120;
  static const Color _fondoArcadeArriba = Color(0xFF2E1760);
  static const Color _fondoArcadeAbajo = Color(0xFF150A30);

  late int _puntos;
  late final Map<String, int> _coleccion;
  _Fase _fase = _Fase.reposo;
  late CajaSuministro _cajaActual;
  int _cantidadTirada = 1; // 1, 3 o 5
  final math.Random _azar = math.Random();

  late final AnimationController _reloj;
  late final AnimationController _cajaCtrl;
  late final AnimationController _destelloCtrl;
  late final ConfettiController _confeti;
  final ScrollController _cinta = ScrollController();
  final ValueNotifier<int> _indiceMarcador = ValueNotifier<int>(-1);

  List<PatoSkin> _itemsCinta = [];
  int _indiceGanador = 0;
  List<_ResultadoTirada> _resultados = [];
  double _anchoVista = 0;
  DateTime _ultimaVibracion = DateTime.now();

  @override
  void initState() {
    super.initState();
    _puntos = widget.puntos;
    _coleccion = Map<String, int>.from(widget.coleccionInicial);
    _cajaActual = _cajasDisponibles.first;
    _reloj = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _cajaCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );
    _destelloCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _confeti = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _reloj.dispose();
    _cajaCtrl.dispose();
    _destelloCtrl.dispose();
    _confeti.dispose();
    _cinta.dispose();
    _indiceMarcador.dispose();
    super.dispose();
  }

  List<PatoSkin> get _catalogoActivoEnMaquina {
    return catalogoPatos.where((p) => p.estaActivoPorTemporada).toList();
  }

  List<PatoSkin> get _catalogoVisibleEnColeccion {
    return catalogoPatos.where((p) {
      return p.estaActivoPorTemporada || (_coleccion[p.id] ?? 0) > 0;
    }).toList();
  }

  List<PatoSkin> _poolParaCaja(CajaSuministro caja) {
    Iterable<PatoSkin> base = _catalogoActivoEnMaquina;
    if (caja.universo != null) {
      base = base.where((p) => p.universo == caja.universo);
    }
    if (caja.soloNoComunes) {
      base = base.where((p) => p.rareza != Rareza.comun);
    }
    return base.toList();
  }

  List<CajaSuministro> get _cajasDisponibles {
    return _catalogoCajas.where((c) => _poolParaCaja(c).isNotEmpty).toList();
  }

  int get _costoTotalActual => _cajaActual.costo * _cantidadTirada;

  // 🎰 SORTEO PONDERADO POR CAJA (RESPETA RAREZAS DISPONIBLES EN EL POOL)
  PatoSkin _sortearSkin(CajaSuministro caja, {Rareza? minima}) {
    List<PatoSkin> pool = _poolParaCaja(caja);
    if (pool.isEmpty) pool = _catalogoActivoEnMaquina;

    if (minima != null) {
      final filtrados =
          pool.where((s) => s.rareza.index >= minima.index).toList();
      if (filtrados.isNotEmpty) {
        pool = filtrados;
      }
    }

    // Agrupar rarezas presentes en este pool y calcular peso proporcional
    final Map<Rareza, List<PatoSkin>> porRareza = {};
    for (final s in pool) {
      porRareza.putIfAbsent(s.rareza, () => []).add(s);
    }

    double totalPeso = 0;
    for (final r in porRareza.keys) {
      totalPeso += (caja.pesosRareza[r] ?? r.pesoDecimal);
    }

    if (totalPeso <= 0) {
      return pool[_azar.nextInt(pool.length)];
    }

    double tirada = _azar.nextDouble() * totalPeso;
    for (final entry in porRareza.entries) {
      final peso = caja.pesosRareza[entry.key] ?? entry.key.pesoDecimal;
      if (tirada < peso) {
        final candidatos = entry.value;
        return candidatos[_azar.nextInt(candidatos.length)];
      }
      tirada -= peso;
    }

    return pool[_azar.nextInt(pool.length)];
  }

  void _prepararCinta(PatoSkin ganador, CajaSuministro caja) {
    const total = 60;
    _indiceGanador = 50 + _azar.nextInt(4);
    _itemsCinta = List.generate(
      total,
      (i) => i == _indiceGanador ? ganador : _sortearSkin(caja),
    );
    _indiceMarcador.value = -1;
  }

  Future<void> _abrirSuministro() async {
    final costoTotal = _costoTotalActual;
    if (_fase != _Fase.reposo || _puntos < costoTotal) return;
    HapticFeedback.mediumImpact();

    final caja = _cajaActual;
    final int n = _cantidadTirada;
    final List<_ResultadoTirada> nuevosResultados = [];
    int totalReembolso = 0;
    PatoSkin? mejorNuevo;

    for (var i = 0; i < n; i++) {
      // En apertura x5, la última cápsula garantiza al menos la rareza destacada de la caja
      final Rareza? minima =
          (n == 5 && i == n - 1) ? caja.rarezaGarantizadaX5 : null;
      final PatoSkin ganador = _sortearSkin(caja, minima: minima);
      final int vecesPrevias = _coleccion[ganador.id] ?? 0;
      final int vecesAhora = vecesPrevias + 1;
      _coleccion[ganador.id] = vecesAhora;

      final bool esNuevo = vecesPrevias == 0;
      final int reembolso = esNuevo ? 0 : caja.reembolsoRepetido;
      totalReembolso += reembolso;

      if (esNuevo) {
        if (mejorNuevo == null ||
            ganador.rareza.index >= mejorNuevo.rareza.index) {
          mejorNuevo = ganador;
        }
      }

      nuevosResultados.add(
        _ResultadoTirada(
          skin: ganador,
          esNuevo: esNuevo,
          vecesTotal: vecesAhora,
          puntosReembolso: reembolso,
          revelado: n == 1,
        ),
      );
    }

    final int gastoNeto = costoTotal - totalReembolso;

    if (n == 1) {
      _prepararCinta(nuevosResultados.first.skin, caja);
    }

    setState(() {
      _puntos -= gastoNeto;
      _resultados = nuevosResultados;
      _fase = _Fase.abriendo;
    });

    // Notificar a Firestore de forma atómica si el callback moderno está conectado
    if (widget.onTiradaCompletada != null) {
      widget.onTiradaCompletada!.call(
        gastoNeto,
        Map<String, int>.from(_coleccion),
        mejorNuevo,
      );
    } else {
      widget.onPuntosCambian?.call(_puntos);
      for (final r in nuevosResultados) {
        widget.onPatoObtenido?.call(r.skin, r.vecesTotal);
      }
    }

    for (var i = 0; i < 5; i++) {
      Future.delayed(
        Duration(milliseconds: 240 * i),
        HapticFeedback.lightImpact,
      );
    }

    await _cajaCtrl.forward(from: 0);
    if (!mounted) return;
    await _destelloCtrl.forward(from: 0);
    if (!mounted) return;

    if (n == 1) {
      setState(() => _fase = _Fase.girando);
      _destelloCtrl.reverse();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await _girarCinta();
    } else {
      HapticFeedback.heavyImpact();
      setState(() => _fase = _Fase.reveladoMultiple);
      _destelloCtrl.reverse();
    }
  }

  Future<void> _girarCinta() async {
    if (_cinta.hasClients) _cinta.jumpTo(0);
    final vista =
        _anchoVista > 0 ? _anchoVista : MediaQuery.of(context).size.width;
    final jitter = (_azar.nextDouble() - 0.5) * _anchoItem * 0.7;
    final destino =
        _indiceGanador * _anchoItem + _anchoItem / 2 - vista / 2 + jitter;

    _cinta.addListener(_alMoverCinta);
    await _cinta.animateTo(
      destino,
      duration: const Duration(milliseconds: 6200),
      curve: Curves.easeOutQuart,
    );
    _cinta.removeListener(_alMoverCinta);
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;
    _revelarUno();
  }

  void _alMoverCinta() {
    if (!_cinta.hasClients) return;
    final vista = _anchoVista > 0 ? _anchoVista : 360.0;
    final indice = ((_cinta.offset + vista / 2) / _anchoItem).floor();
    if (indice != _indiceMarcador.value) {
      _indiceMarcador.value = indice;
      final ahora = DateTime.now();
      if (ahora.difference(_ultimaVibracion).inMilliseconds > 45) {
        HapticFeedback.selectionClick();
        _ultimaVibracion = ahora;
      }
    }
  }

  void _revelarUno() {
    final ganador = _resultados.first.skin;
    HapticFeedback.heavyImpact();
    if (ganador.rareza == Rareza.legendaria ||
        ganador.rareza == Rareza.jackpot) {
      HapticFeedback.vibrate();
    }
    _confeti.play();
    setState(() => _fase = _Fase.revelado);
  }

  void _revelarTarjetaMultiple(int index) {
    final res = _resultados[index];
    if (res.revelado) {
      _inspeccionarPato(res.skin, res.vecesTotal);
      return;
    }

    HapticFeedback.mediumImpact();
    if (res.skin.rareza.index >= Rareza.epica.index) {
      HapticFeedback.heavyImpact();
      _confeti.play();
    }
    setState(() {
      res.revelado = true;
    });
  }

  void _revelarTodasMultiples() {
    final bool huboAlta = _resultados.any(
      (r) => !r.revelado && r.skin.rareza.index >= Rareza.epica.index,
    );
    HapticFeedback.heavyImpact();
    setState(() {
      for (final r in _resultados) {
        r.revelado = true;
      }
    });
    if (huboAlta) {
      _confeti.play();
    }
  }

  void _volverAlLobby() {
    _cajaCtrl.value = 0;
    _destelloCtrl.value = 0;
    _indiceMarcador.value = -1;
    setState(() {
      _fase = _Fase.reposo;
      _resultados = [];
    });
  }

  void _mostrarProbabilidadesCaja(CajaSuministro caja) {
    HapticFeedback.selectionClick();
    final pool = _poolParaCaja(caja);
    final Map<Rareza, int> conteos = {};
    for (final s in pool) {
      conteos[s.rareza] = (conteos[s.rareza] ?? 0) + 1;
    }
    double sumaActiva = 0;
    for (final r in conteos.keys) {
      sumaActiva += caja.pesosRareza[r] ?? r.pesoDecimal;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_fondoArcadeArriba, _fondoArcadeAbajo],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '${caja.emoji} ${caja.nombre}',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${pool.length} patitos en esta caja · Reembolso 60% en repetidos (+${caja.reembolsoRepetido} pts)',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 14),
                ...Rareza.values.where((r) => (conteos[r] ?? 0) > 0).map((r) {
                  final peso = caja.pesosRareza[r] ?? r.pesoDecimal;
                  final pct = sumaActiva > 0 ? (peso / sumaActiva) * 100 : 0.0;
                  final pctTexto =
                      pct < 0.1
                          ? '${pct.toStringAsFixed(2)}%'
                          : '${pct.toStringAsFixed(1)}%';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: r.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${r.nombre} (${conteos[r]} skins)',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          pctTexto,
                          style: GoogleFonts.poppins(
                            color: r.color,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: caja.colorPrimario.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    '✨ Bono x5: Al abrir 5 cajas juntas, al menos 1 patito será ${caja.rarezaGarantizadaX5.nombre} o superior.',
                    style: GoogleFonts.poppins(
                      color: colorAmarilloTese,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _inspeccionarPato(PatoSkin skin, int cantidad) {
    if (cantidad <= 0) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🔒 Pato misterioso de "${skin.universo.nombre}". ¡Sigue abriendo cajas!',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF2B195C),
                    const Color(0xFF150A30),
                    skin.rareza.color.withValues(alpha: 0.35),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: skin.rareza.color, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: skin.rareza.color.withValues(alpha: 0.45),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${skin.universo.emoji} ${skin.universo.nombre}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: skin.rareza.color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Tienes x$cantidad',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF150A30),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PatoVista(skin: skin, reloj: _reloj, tamano: 185),
                  const SizedBox(height: 10),
                  _etiquetaRareza(skin),
                  const SizedBox(height: 10),
                  Text(
                    skin.nombre,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    skin.frase,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: skin.rareza.color,
                        foregroundColor: const Color(0xFF150A30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        'Cerrar Inspección',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _mostrarColeccion() {
    UniversoPato? filtroModal;
    final listaBase = _catalogoVisibleEnColeccion;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => StatefulBuilder(
            builder: (contextModal, setStateModal) {
              final listaMostrar =
                  filtroModal == null
                      ? listaBase
                      : listaBase
                          .where((p) => p.universo == filtroModal)
                          .toList();

              return Container(
                height: MediaQuery.of(ctx).size.height * 0.84,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_fondoArcadeArriba, _fondoArcadeAbajo],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Multiverso de Patitos · ${_coleccion.length}/${listaBase.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Toca cualquier patito desbloqueado para verlo en alta definición ✨',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: Colors.white60,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text('🌌 Todos (${listaBase.length})'),
                            selected: filtroModal == null,
                            selectedColor: colorAmarilloTese,
                            backgroundColor: Colors.white12,
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color:
                                  filtroModal == null
                                      ? const Color(0xFF150A30)
                                      : Colors.white,
                            ),
                            onSelected:
                                (_) => setStateModal(() => filtroModal = null),
                          ),
                          const SizedBox(width: 6),
                          ...UniversoPato.values.map((u) {
                            final sel = filtroModal == u;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text('${u.emoji} ${u.nombre}'),
                                selected: sel,
                                selectedColor: u.colorTema,
                                backgroundColor: Colors.white12,
                                labelStyle: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      sel
                                          ? const Color(0xFF150A30)
                                          : Colors.white,
                                ),
                                onSelected:
                                    (_) => setStateModal(() => filtroModal = u),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.76,
                            ),
                        itemCount: listaMostrar.length,
                        itemBuilder: (_, i) {
                          final pato = listaMostrar[i];
                          final cant = _coleccion[pato.id] ?? 0;
                          return _CeldaColeccion(
                            skin: pato,
                            cantidad: cant,
                            reloj: _reloj,
                            onTap: () => _inspeccionarPato(pato, cant),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Rareza? rarezaDestacada =
        _resultados.isNotEmpty
            ? _resultados
                .map((r) => r.skin.rareza)
                .reduce((a, b) => a.index >= b.index ? a : b)
            : null;

    final Color colorAcento =
        (_fase == _Fase.revelado && _resultados.isNotEmpty)
            ? _resultados.first.skin.rareza.color
            : _cajaActual.colorPrimario;

    final bool puedeVerColeccion =
        _fase == _Fase.reposo ||
        _fase == _Fase.revelado ||
        _fase == _Fase.reveladoMultiple;

    final int particulas =
        (rarezaDestacada == Rareza.legendaria ||
                rarezaDestacada == Rareza.jackpot)
            ? 90
            : (rarezaDestacada != null && rarezaDestacada.index >= 2 ? 45 : 25);

    return Scaffold(
      backgroundColor: _fondoArcadeAbajo,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Suministros Gachapón 🦆',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 17.5,
          ),
        ),
        actions:
            puedeVerColeccion
                ? [
                  TextButton.icon(
                    onPressed: _mostrarColeccion,
                    icon: const Icon(
                      Icons.collections_bookmark_rounded,
                      color: colorAmarilloTese,
                      size: 20,
                    ),
                    label: Text(
                      '${_coleccion.length}/${_catalogoVisibleEnColeccion.length}',
                      style: GoogleFonts.poppins(
                        color: colorAmarilloTese,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ]
                : null,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 1.1,
                  colors: [
                    colorAcento.withValues(alpha: 0.40),
                    _fondoArcadeArriba,
                    _fondoArcadeAbajo,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _reloj,
                builder:
                    (context, _) => CustomPaint(
                      painter: _PintorParticulasFondo(
                        _reloj.value,
                        colorAcento,
                      ),
                    ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: kToolbarHeight - 14),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                child: _contenido(colorAcento),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _destelloCtrl,
                builder:
                    (context, _) => Opacity(
                      opacity: _destelloCtrl.value,
                      child: Container(color: Colors.white),
                    ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.3),
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: _confeti,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: particulas,
                gravity: 0.25,
                emissionFrequency: 0.05,
                colors: [
                  rarezaDestacada?.color ?? colorAmarilloTese,
                  Colors.white,
                  colorAmarilloTese,
                  const Color(0xFF38B6FF),
                  const Color(0xFFFF4D8D),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenido(Color colorAcento) {
    switch (_fase) {
      case _Fase.reposo:
      case _Fase.abriendo:
        return KeyedSubtree(
          key: const ValueKey('lobby_caja'),
          child: _vistaLobbyCaja(colorAcento),
        );
      case _Fase.girando:
        return KeyedSubtree(key: const ValueKey('cinta'), child: _vistaCinta());
      case _Fase.revelado:
        return KeyedSubtree(
          key: const ValueKey('revelado_uno'),
          child: _vistaReveladoUno(),
        );
      case _Fase.reveladoMultiple:
        return KeyedSubtree(
          key: const ValueKey('revelado_multi'),
          child: _vistaReveladoMultiple(),
        );
    }
  }

  Widget _pildoraPuntos() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: colorAmarilloTese.withValues(alpha: 0.8),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.stars_rounded, color: colorAmarilloTese, size: 20),
          const SizedBox(width: 8),
          Text(
            '$_puntos pts disponibles',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vistaLobbyCaja(Color colorAcento) {
    final cajas = _cajasDisponibles;
    final int costoTotal = _costoTotalActual;
    final bool alcanza = _puntos >= costoTotal;
    final bool reposo = _fase == _Fase.reposo;
    final int totalEnCaja = _poolParaCaja(_cajaActual).length;

    return Column(
      children: [
        _pildoraPuntos(),
        const SizedBox(height: 8),

        // BANNER DE TEMPORADA
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7A00), Color(0xFFFF007F)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            obtenerNombreEventoActivo(),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // CARRUSEL DE CAJAS DE SUMINISTROS
        SizedBox(
          height: 86,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cajas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final caja = cajas[idx];
              final bool sel = caja.id == _cajaActual.id;
              return GestureDetector(
                onTap: () {
                  if (!reposo) return;
                  HapticFeedback.selectionClick();
                  setState(() => _cajaActual = caja);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 148,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient:
                        sel
                            ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                caja.colorPrimario.withValues(alpha: 0.35),
                                caja.colorSecundario.withValues(alpha: 0.65),
                              ],
                            )
                            : null,
                    color: sel ? null : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: sel ? caja.colorPrimario : Colors.white12,
                      width: sel ? 2.2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            caja.emoji,
                            style: const TextStyle(fontSize: 18),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  sel
                                      ? caja.colorPrimario
                                      : Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${caja.costo} pts',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color:
                                    sel
                                        ? const Color(0xFF150A30)
                                        : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        caja.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        caja.subtitulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // CAJA CENTRAL ANIMADA (SUPPLY DROP)
        Expanded(
          child: Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_reloj, _cajaCtrl]),
              builder: (context, _) {
                final t = _reloj.value;
                final s = Curves.easeIn.transform(_cajaCtrl.value);
                final flotar = math.sin(t * 2 * math.pi) * 7 * (1 - s);
                final vibrarX =
                    math.sin(_cajaCtrl.value * math.pi * 22) * 8 * s;
                final giro =
                    math.sin(_cajaCtrl.value * math.pi * 16) * 0.14 * s;
                return Transform.translate(
                  offset: Offset(vibrarX, flotar),
                  child: Transform.rotate(
                    angle: giro,
                    child: Transform.scale(
                      scale: 1 + 0.12 * s,
                      child: _widgetCajaCentral(s),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // INFO DE PROBABILIDADES Y REEMBOLSO 60%
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  '$totalEnCaja skins · Repetido devuelve 60% (+${_cajaActual.reembolsoRepetido} pts)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _mostrarProbabilidadesCaja(_cajaActual),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.percent_rounded,
                        size: 13,
                        color: colorAmarilloTese,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Prob.',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: colorAmarilloTese,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // SELECTOR DE CANTIDAD (x1, x3, x5)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children:
                const [1, 3, 5].map((cant) {
                  final bool activo = _cantidadTirada == cant;
                  final int precioCant = _cajaActual.costo * cant;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: cant == 5 ? 0 : 8),
                      child: GestureDetector(
                        onTap: () {
                          if (!reposo) return;
                          HapticFeedback.selectionClick();
                          setState(() => _cantidadTirada = cant);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                activo
                                    ? colorAcento
                                    : Colors.white.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                                  activo
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.18),
                              width: activo ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                cant == 1
                                    ? 'x1 Ruleta'
                                    : (cant == 5 ? 'x5 ★ Bono' : 'x3 Drop'),
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color:
                                      activo
                                          ? const Color(0xFF150A30)
                                          : Colors.white,
                                ),
                              ),
                              Text(
                                '$precioCant pts',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      activo
                                          ? const Color(0xFF150A30)
                                          : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // BOTÓN PRINCIPAL DE APERTURA
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: (reposo && alcanza) ? _abrirSuministro : null,
              icon: Icon(
                _cantidadTirada == 1
                    ? Icons.casino_rounded
                    : Icons.inventory_2_rounded,
                size: 22,
              ),
              label: Text(
                'Abrir Suministro x$_cantidadTirada · $costoTotal pts',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorAcento,
                foregroundColor: const Color(0xFF150A30),
                disabledBackgroundColor: Colors.white12,
                disabledForegroundColor: Colors.white38,
                elevation: 10,
                shadowColor: colorAcento.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          alcanza
              ? (_cantidadTirada == 5
                  ? 'Bono activo: mínimo 1 ${_cajaActual.rarezaGarantizadaX5.nombre}+ garantizado ✨'
                  : (_cantidadTirada == 3
                      ? 'Apertura rápida estilo Supply Drop (3 tarjetas)'
                      : 'Giro clásico en ruleta para ${_cajaActual.nombre}'))
              : 'Te faltan ${costoTotal - _puntos} pts. ¡Haz pedidos en cafetería para ganar más!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _widgetCajaCentral(double energia) {
    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 175,
            height: 175,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _cajaActual.colorPrimario.withValues(
                    alpha: 0.32 + 0.38 * energia,
                  ),
                  blurRadius: 60 + 45 * energia,
                  spreadRadius: 10 + 18 * energia,
                ),
              ],
            ),
          ),
          CustomPaint(
            size: const Size(185, 185),
            painter: _PintorCajaSuministro(
              energia,
              _cajaActual.colorPrimario,
              _cajaActual.colorSecundario,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 46),
            child: Text(
              _cajaActual.emoji,
              style: TextStyle(fontSize: 34 + energia * 6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desvanecido(bool izquierda) {
    return Container(
      width: 65,
      height: 190,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: izquierda ? Alignment.centerLeft : Alignment.centerRight,
          end: izquierda ? Alignment.centerRight : Alignment.centerLeft,
          colors: [_fondoArcadeAbajo, _fondoArcadeAbajo.withValues(alpha: 0)],
        ),
      ),
    );
  }

  Widget _vistaCinta() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _pildoraPuntos(),
        const SizedBox(height: 28),
        Text(
          '¡Abriendo ${_cajaActual.nombre}!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '¿Saldrá una Legendaria o el Jackpot TESE?',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: double.infinity,
          height: 190,
          child: LayoutBuilder(
            builder: (context, c) {
              _anchoVista = c.maxWidth;
              return Stack(
                children: [
                  ListView.builder(
                    controller: _cinta,
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemExtent: _anchoItem,
                    itemCount: _itemsCinta.length,
                    itemBuilder:
                        (context, i) => ValueListenableBuilder<int>(
                          valueListenable: _indiceMarcador,
                          builder:
                              (context, activo, _) => _TarjetaCinta(
                                skin: _itemsCinta[i],
                                reloj: _reloj,
                                activa: activo == i,
                              ),
                        ),
                  ),
                  IgnorePointer(
                    child: Row(
                      children: [
                        _desvanecido(true),
                        const Spacer(),
                        _desvanecido(false),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 3,
                      height: 190,
                      decoration: BoxDecoration(
                        color: colorAmarilloTese,
                        boxShadow: [
                          BoxShadow(
                            color: colorAmarilloTese.withValues(alpha: 0.8),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Align(
                    alignment: Alignment.topCenter,
                    child: Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 44,
                      color: colorAmarilloTese,
                    ),
                  ),
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: Icon(
                      Icons.arrow_drop_up_rounded,
                      size: 44,
                      color: colorAmarilloTese,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _etiquetaRareza(PatoSkin pato) {
    final c = pato.rareza.color;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c, ajustarLuzPato(c, 0.12)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 16),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i <= pato.rareza.index; i++)
                const Icon(
                  Icons.star_rounded,
                  size: 15,
                  color: Color(0xFF150A30),
                ),
              const SizedBox(width: 5),
              Text(
                pato.rareza.nombre.toUpperCase(),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1.5,
                  color: const Color(0xFF150A30),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white30),
          ),
          child: Text(
            '${pato.universo.emoji} ${pato.universo.nombre}',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 11.5,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _vistaReveladoUno() {
    final res = _resultados.first;
    final pato = res.skin;
    final color = pato.rareza.color;
    final alcanza = _puntos >= _costoTotalActual;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      child: Column(
        children: [
          SizedBox(
            height: 280,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _reloj,
                    builder:
                        (context, _) => CustomPaint(
                          painter: _PintorRayos(color, _reloj.value),
                        ),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.elasticOut,
                  builder:
                      (context, v, child) =>
                          Transform.scale(scale: v, child: child),
                  child: AnimatedBuilder(
                    animation: _reloj,
                    builder:
                        (context, child) => Transform.translate(
                          offset: Offset(
                            0,
                            math.sin(_reloj.value * 2 * math.pi) * 9,
                          ),
                          child: child,
                        ),
                    child: PatoVista(skin: pato, reloj: _reloj, tamano: 220),
                  ),
                ),
              ],
            ),
          ),
          _etiquetaRareza(pato),
          const SizedBox(height: 12),
          Text(
            pato.nombre,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pato.frase,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color:
                  res.esNuevo
                      ? colorAmarilloTese
                      : const Color(0xFF00E5A3).withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
              border:
                  res.esNuevo
                      ? null
                      : Border.all(color: const Color(0xFF00E5A3)),
            ),
            child: Text(
              res.esNuevo
                  ? '¡NUEVO EN TU COLECCIÓN Y EQUIPADO!'
                  : 'Repetido (x${res.vecesTotal}) · +${res.puntosReembolso} pts devueltos (60%)',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color:
                    res.esNuevo
                        ? const Color(0xFF150A30)
                        : const Color(0xFF00E5A3),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _mostrarColeccion,
                  icon: const Icon(Icons.collections_bookmark_rounded),
                  label: Text(
                    'Colección',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _volverAlLobby,
                  icon: const Icon(Icons.inventory_2_rounded),
                  label: Text(
                    alcanza ? 'Otra caja' : 'Listo',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w900),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorAmarilloTese,
                    foregroundColor: const Color(0xFF150A30),
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vistaReveladoMultiple() {
    final bool todosRevelados = _resultados.every((r) => r.revelado);
    final int totalReembolso = _resultados.fold<int>(
      0,
      (acc, r) => acc + r.puntosReembolso,
    );
    final int totalNuevos = _resultados.where((r) => r.esNuevo).length;

    return Column(
      children: [
        _pildoraPuntos(),
        const SizedBox(height: 10),
        Text(
          todosRevelados
              ? '¡Suministro x${_resultados.length} Abierto!'
              : 'Toca cada tarjeta para revelar 🦆',
          style: GoogleFonts.poppins(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          todosRevelados
              ? '$totalNuevos nuevo(s)${totalReembolso > 0 ? ' · +$totalReembolso pts reembolsados (60%)' : ''}'
              : 'El brillo indica la rareza del patito adentro',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color:
                todosRevelados && totalReembolso > 0
                    ? const Color(0xFF00E5A3)
                    : Colors.white70,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: List.generate(_resultados.length, (idx) {
                final res = _resultados[idx];
                final color = res.skin.rareza.color;
                return GestureDetector(
                  onTap: () => _revelarTarjetaMultiple(idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    width: _resultados.length == 3 ? 112 : 108,
                    height: 172,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors:
                            res.revelado
                                ? [
                                  const Color(0xFF2B195C),
                                  color.withValues(alpha: 0.45),
                                ]
                                : [
                                  const Color(0xFF1E1242),
                                  color.withValues(alpha: 0.28),
                                ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: color,
                        width: res.revelado ? 2.4 : 1.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(
                            alpha: res.revelado ? 0.55 : 0.35,
                          ),
                          blurRadius: res.revelado ? 16 : 10,
                        ),
                      ],
                    ),
                    child:
                        res.revelado
                            ? Column(
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          res.esNuevo
                                              ? colorAmarilloTese
                                              : const Color(0xFF00E5A3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      res.esNuevo
                                          ? 'NUEVO'
                                          : '+${res.puntosReembolso} pts',
                                      style: GoogleFonts.poppins(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF150A30),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: PatoVista(
                                    skin: res.skin,
                                    reloj: _reloj,
                                    tamano: 84,
                                  ),
                                ),
                                Text(
                                  res.skin.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  res.skin.rareza.nombre,
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              ],
                            )
                            : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_rounded,
                                  color: color,
                                  size: 42,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  res.skin.rareza.nombre.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: color,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Toca aquí',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                  ),
                );
              }),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child:
              todosRevelados
                  ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _mostrarColeccion,
                          icon: const Icon(Icons.collections_bookmark_rounded),
                          label: Text(
                            'Colección',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white38),
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _volverAlLobby,
                          icon: const Icon(Icons.inventory_2_rounded),
                          label: Text(
                            'Seguir',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorAmarilloTese,
                            foregroundColor: const Color(0xFF150A30),
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                  : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _revelarTodasMultiples,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(
                        'Revelar Todo',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorAmarilloTese,
                        foregroundColor: const Color(0xFF150A30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                    ),
                  ),
        ),
      ],
    );
  }
}
