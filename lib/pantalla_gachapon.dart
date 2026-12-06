import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colores.dart';
import 'catalogo_patos.dart';

export 'catalogo_patos.dart';

// ═════════════════════ CATEGORÍAS DE HUEVITOS GACHAPÓN ═════════════════════

class CategoriaHuevo {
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

  const CategoriaHuevo({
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

const List<CategoriaHuevo> _catalogoCategorias = [
  CategoriaHuevo(
    id: 'estandar',
    nombre: 'Huevo Multiverso',
    subtitulo: 'Todos los universos activos',
    emoji: '🥚',
    costo: 50,
    colorPrimario: Color(0xFFFFB800),
    colorSecundario: Color(0xFF7C3AED),
    universo: null,
    rarezaGarantizadaX5: Rareza.rara,
    pesosRareza: _pesosEstandar,
  ),
  CategoriaHuevo(
    id: 'tese',
    nombre: 'Huevo Carreras TESE',
    subtitulo: 'Solo patitos del campus',
    emoji: '🎓',
    costo: 80,
    colorPrimario: Color(0xFF00E5A3),
    colorSecundario: Color(0xFF047857),
    universo: UniversoPato.tese,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosTematica,
  ),
  CategoriaHuevo(
    id: 'marvel',
    nombre: 'Huevo Héroes',
    subtitulo: 'Spidey, Iron-Pato, Capi y más',
    emoji: '🕷️',
    costo: 80,
    colorPrimario: Color(0xFFFF3864),
    colorSecundario: Color(0xFF991B1B),
    universo: UniversoPato.marvel,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosTematica,
  ),
  CategoriaHuevo(
    id: 'leyendas',
    nombre: 'Huevo Anime & Ídolos',
    subtitulo: 'Bocchi, Gojo, Deseo 5★ y más',
    emoji: '🎸',
    costo: 80,
    colorPrimario: Color(0xFFFF8C00),
    colorSecundario: Color(0xFF9A3412),
    universo: UniversoPato.leyendas,
    rarezaGarantizadaX5: Rareza.epica,
    pesosRareza: _pesosTematica,
  ),
  CategoriaHuevo(
    id: 'temporal',
    nombre: 'Huevo de Temporada',
    subtitulo: 'Exclusivos del evento activo',
    emoji: '🎄',
    costo: 80,
    colorPrimario: Color(0xFFFF4D8D),
    colorSecundario: Color(0xFFDC2626),
    universo: UniversoPato.temporal,
    rarezaGarantizadaX5: Rareza.mitica,
    pesosRareza: _pesosTematica,
  ),
  CategoriaHuevo(
    id: 'vip',
    nombre: 'Huevo Dorado VIP',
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

  bool get esDorado =>
      skin.rareza == Rareza.legendaria || skin.rareza == Rareza.jackpot;
}

// ═════════════════════ HUEVITO CON RUPTURA REAL EN 2 MITADES + FRAGMENTOS ═════════════════════

class _PintorHuevoRuptura extends CustomPainter {
  /// 0.0 -> 1.0: avance de las grietas luminosas antes de estallar
  final double grietas;

  /// 0.0 -> 1.0: separación del cascarón en dos mitades + fragmentos volando
  final double apertura;
  final Color colorAcento;
  final Color colorLuzInterna;

  const _PintorHuevoRuptura({
    required this.grietas,
    required this.apertura,
    required this.colorAcento,
    required this.colorLuzInterna,
  });

  Path _crearFormaHuevo(double w, double h) {
    return Path()
      ..moveTo(w * 0.5, 0)
      ..cubicTo(w * 0.78, 0, w * 1.0, h * 0.38, w * 1.0, h * 0.65)
      ..cubicTo(w * 1.0, h * 0.88, w * 0.78, h, w * 0.5, h)
      ..cubicTo(w * 0.22, h, 0, h * 0.88, 0, h * 0.65)
      ..cubicTo(0, h * 0.38, w * 0.22, 0, w * 0.5, 0)
      ..close();
  }

  List<Offset> _lineaZigZag(double w, double h) => [
    Offset(-w * 0.05, h * 0.49),
    Offset(w * 0.20, h * 0.42),
    Offset(w * 0.38, h * 0.55),
    Offset(w * 0.54, h * 0.43),
    Offset(w * 0.74, h * 0.54),
    Offset(w * 1.05, h * 0.46),
  ];

  void _dibujarCuerpoHuevo(Canvas canvas, Size size, double opacidad) {
    final w = size.width;
    final h = size.height;
    final huevo = _crearFormaHuevo(w, h);

    canvas.drawPath(
      huevo,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.26, -0.36),
          radius: 1.08,
          colors: [
            Colors.white.withValues(alpha: opacidad),
            const Color(0xFFFFF5D9).withValues(alpha: opacidad),
            colorAcento.withValues(alpha: 0.72 * opacidad),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.save();
    canvas.clipPath(huevo);
    final mancha =
        Paint()..color = colorAcento.withValues(alpha: 0.42 * opacidad);
    canvas.drawCircle(Offset(w * 0.29, h * 0.42), w * 0.09, mancha);
    canvas.drawCircle(Offset(w * 0.71, h * 0.31), w * 0.068, mancha);
    canvas.drawCircle(Offset(w * 0.73, h * 0.67), w * 0.10, mancha);
    canvas.drawCircle(Offset(w * 0.24, h * 0.73), w * 0.068, mancha);
    canvas.drawCircle(Offset(w * 0.50, h * 0.87), w * 0.075, mancha);
    canvas.restore();

    canvas.drawOval(
      Rect.fromLTWH(w * 0.22, h * 0.14, w * 0.15, h * 0.22),
      Paint()..color = Colors.white.withValues(alpha: 0.80 * opacidad),
    );
    canvas.drawPath(
      huevo,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..color = Colors.white.withValues(alpha: 0.90 * opacidad),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centro = Offset(w * 0.5, h * 0.50);

    // 1. Rayos de luz escapando del huevo cuando está por estallar o abriéndose
    final intensidadLuz = (grietas * 0.55 + apertura * 1.1).clamp(0.0, 1.0);
    if (intensidadLuz > 0.15) {
      final radioLuz = w * (0.55 + apertura * 0.85);
      canvas.drawCircle(
        centro,
        radioLuz,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(
                alpha: (0.85 * intensidadLuz).clamp(0, 1),
              ),
              colorLuzInterna.withValues(
                alpha: (0.65 * intensidadLuz).clamp(0, 1),
              ),
              colorLuzInterna.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: centro, radius: radioLuz)),
      );

      // Rayos volumétricos saliendo en estrella
      const numRayos = 8;
      for (int i = 0; i < numRayos; i++) {
        final ang = i * (2 * math.pi / numRayos) + apertura * 0.7;
        final largo = w * (0.45 + apertura * 0.75);
        final anchoAng = 0.14 * (1 - apertura * 0.3);
        final rayo =
            Path()
              ..moveTo(centro.dx, centro.dy)
              ..lineTo(
                centro.dx + largo * math.cos(ang - anchoAng),
                centro.dy + largo * math.sin(ang - anchoAng),
              )
              ..lineTo(
                centro.dx + largo * math.cos(ang + anchoAng),
                centro.dy + largo * math.sin(ang + anchoAng),
              )
              ..close();
        canvas.drawPath(
          rayo,
          Paint()
            ..color = colorLuzInterna.withValues(
              alpha: (0.36 * intensidadLuz * (1 - apertura * 0.5)).clamp(0, 1),
            ),
        );
      }
    }

    // 2. Si aún NO se parte en dos, dibuja huevo entero + grietas progresivas
    if (apertura <= 0.001) {
      _dibujarCuerpoHuevo(canvas, size, 1.0);
      if (grietas > 0) {
        _dibujarGrietaProgresiva(canvas, _lineaZigZag(w, h), grietas);
        if (grietas > 0.35) {
          final avanceSec = ((grietas - 0.35) / 0.65).clamp(0.0, 1.0);
          _dibujarGrietaProgresiva(canvas, [
            Offset(w * 0.54, h * 0.43),
            Offset(w * 0.46, h * 0.27),
            Offset(w * 0.60, h * 0.18),
          ], avanceSec);
          _dibujarGrietaProgresiva(canvas, [
            Offset(w * 0.38, h * 0.55),
            Offset(w * 0.48, h * 0.72),
            Offset(w * 0.36, h * 0.84),
          ], avanceSec);
        }
      }
      return;
    }

    // 3. ¡Ruptura real! El cascarón se divide en mitad superior e inferior
    final opacidadCascaron = (1.0 - Curves.easeIn.transform(apertura)).clamp(
      0.0,
      1.0,
    );
    final zig = _lineaZigZag(w, h);

    final clipArriba =
        Path()
          ..moveTo(-w, -h)
          ..lineTo(w * 2, -h);
    for (final pt in zig.reversed) {
      clipArriba.lineTo(pt.dx, pt.dy);
    }
    clipArriba.close();

    final clipAbajo = Path()..moveTo(-w, h * 2);
    for (final pt in zig) {
      clipAbajo.lineTo(pt.dx, pt.dy);
    }
    clipAbajo
      ..lineTo(w * 2, h * 2)
      ..close();

    // Mitad inferior cayendo y abriéndose
    if (opacidadCascaron > 0.02) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.75 + apertura * h * 0.22);
      canvas.rotate(apertura * 0.18);
      canvas.translate(-w * 0.5, -h * 0.75);
      canvas.clipPath(clipAbajo);
      _dibujarCuerpoHuevo(canvas, size, opacidadCascaron);
      canvas.restore();

      // Mitad superior saliendo disparada y girando
      canvas.save();
      canvas.translate(
        w * 0.5 + apertura * w * 0.22,
        h * 0.30 - apertura * h * 0.52,
      );
      canvas.rotate(-apertura * 0.75);
      canvas.translate(-w * 0.5, -h * 0.30);
      canvas.clipPath(clipArriba);
      _dibujarCuerpoHuevo(canvas, size, opacidadCascaron);
      canvas.restore();
    }

    // 4. Fragmentos de cascarón + chispas disparándose al estallar
    const fragmentos = 8;
    for (int i = 0; i < fragmentos; i++) {
      final ang = i * (2 * math.pi / fragmentos) + 0.35;
      final dist = w * (0.18 + apertura * 0.78);
      final gravedad = apertura * apertura * h * 0.22;
      final pos = Offset(
        centro.dx + math.cos(ang) * dist,
        centro.dy + math.sin(ang) * dist + gravedad,
      );
      final tam = (6.5 + (i % 3) * 2.5) * (1 - apertura * 0.45);
      final alpha = (1 - apertura).clamp(0.0, 1.0);

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(ang + apertura * 4.5);
      final shard =
          Path()
            ..moveTo(0, -tam)
            ..lineTo(tam * 0.85, tam * 0.7)
            ..lineTo(-tam * 0.75, tam * 0.5)
            ..close();
      canvas.drawPath(
        shard,
        Paint()
          ..color = (i.isEven ? const Color(0xFFFFF8E1) : colorAcento)
              .withValues(alpha: alpha),
      );
      canvas.restore();

      // Chispitas brillantes acompañando
      final posChispa = Offset(
        centro.dx + math.cos(ang + 0.25) * dist * 1.18,
        centro.dy + math.sin(ang + 0.25) * dist * 1.18,
      );
      canvas.drawCircle(
        posChispa,
        3.2 * alpha + 0.8,
        Paint()..color = colorLuzInterna.withValues(alpha: alpha),
      );
    }
  }

  void _dibujarGrietaProgresiva(
    Canvas canvas,
    List<Offset> puntos,
    double progreso,
  ) {
    final tramos = puntos.length - 1;
    final avance = progreso.clamp(0.0, 1.0) * tramos;
    final completos = avance.floor();
    final camino = Path()..moveTo(puntos[0].dx, puntos[0].dy);
    for (var i = 1; i <= completos && i < puntos.length; i++) {
      camino.lineTo(puntos[i].dx, puntos[i].dy);
    }
    if (completos < tramos) {
      final a = puntos[completos];
      final b = puntos[completos + 1];
      final f = avance - completos;
      camino.lineTo(a.dx + (b.dx - a.dx) * f, a.dy + (b.dy - a.dy) * f);
    }
    canvas.drawPath(
      camino,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeJoin = StrokeJoin.round
        ..color = colorLuzInterna.withValues(alpha: 0.92)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      camino,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorHuevoRuptura oldDelegate) =>
      oldDelegate.grietas != grietas ||
      oldDelegate.apertura != apertura ||
      oldDelegate.colorAcento != colorAcento ||
      oldDelegate.colorLuzInterna != colorLuzInterna;
}

// ═════════════════════ CINEMÁTICA ESTELAR TIPO GENSHIN IMPACT ═════════════════════

class _PintorMeteoroDeseo extends CustomPainter {
  final double progreso;
  final bool esJackpot;

  const _PintorMeteoroDeseo(this.progreso, this.esJackpot);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Nebulosa suave en el horizonte
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.55),
      w * 0.72,
      Paint()
        ..shader = RadialGradient(
          colors: [
            (esJackpot ? const Color(0xFF00F5D4) : const Color(0xFFFFB800))
                .withValues(alpha: (0.12 + progreso * 0.22).clamp(0, 0.35)),
            const Color(0xFF3B1D8F).withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(w * 0.5, h * 0.55), radius: w * 0.72),
        ),
    );

    // Campo de estrellas parpadeantes con sensación de velocidad
    for (int i = 0; i < 55; i++) {
      final sx = ((i * 89) % 100) / 100 * w;
      final sy = ((i * 53) % 100) / 100 * h;
      final op = (0.20 + 0.75 * math.sin(progreso * 9 + i).abs()).clamp(
        0.0,
        1.0,
      );
      canvas.drawCircle(
        Offset(sx, sy),
        0.9 + (i % 3) * 0.85,
        Paint()..color = Colors.white.withValues(alpha: op),
      );
    }

    // Fase 1 (0.0 -> 0.70): Estrella fugaz cruzando en arco y volviéndose ORO PURO
    final tVuelo = (progreso / 0.70).clamp(0.0, 1.0);
    final tCurva = Curves.easeInCubic.transform(tVuelo);

    // Cambio de color icónico: Azul celeste -> Morado -> DORADO INTENSO (o Prismático Jackpot)
    final Color colorPrincipal;
    if (esJackpot) {
      colorPrincipal =
          tVuelo < 0.35
              ? Color.lerp(
                const Color(0xFF38B6FF),
                const Color(0xFFFFD700),
                tVuelo / 0.35,
              )!
              : Color.lerp(
                const Color(0xFFFFD700),
                const Color(0xFF00F5D4),
                (tVuelo - 0.35) / 0.65,
              )!;
    } else {
      colorPrincipal =
          tVuelo < 0.28
              ? Color.lerp(
                const Color(0xFF60A5FA),
                const Color(0xFFB56BFF),
                tVuelo / 0.28,
              )!
              : Color.lerp(
                const Color(0xFFB56BFF),
                const Color(0xFFFFD700),
                ((tVuelo - 0.28) / 0.32).clamp(0.0, 1.0),
              )!;
    }

    final Color colorNucleo =
        tVuelo > 0.38 ? const Color(0xFFFFFBE6) : Colors.white;

    Offset puntoEnTrayectoria(double u) {
      final p0 = Offset(w * 1.12, h * 0.06);
      final p1 = Offset(w * 0.36, h * 0.22);
      final p2 = Offset(w * 0.50, h * 0.50);
      final inv = 1 - u;
      return Offset(
        inv * inv * p0.dx + 2 * inv * u * p1.dx + u * u * p2.dx,
        inv * inv * p0.dy + 2 * inv * u * p1.dy + u * u * p2.dy,
      );
    }

    if (progreso < 0.76) {
      final estela = Path();
      const pasos = 28;
      final inicioEstela = (tCurva - 0.42).clamp(0.0, 1.0);
      for (int i = 0; i <= pasos; i++) {
        final u = inicioEstela + (tCurva - inicioEstela) * (i / pasos);
        final pt = puntoEnTrayectoria(u);
        if (i == 0) {
          estela.moveTo(pt.dx, pt.dy);
        } else {
          estela.lineTo(pt.dx, pt.dy);
        }
      }

      // Halo exterior de la estela
      canvas.drawPath(
        estela,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round
          ..color = colorPrincipal.withValues(alpha: 0.42)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
      // Estela media
      canvas.drawPath(
        estela,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round
          ..color = colorPrincipal.withValues(alpha: 0.85),
      );
      // Núcleo blanco incandescente
      canvas.drawPath(
        estela,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.5
          ..strokeCap = StrokeCap.round
          ..color = colorNucleo,
      );

      // Chispas y mini-estrellas desprendidas del cometa
      final cabeza = puntoEnTrayectoria(tCurva);
      for (int i = 0; i < 18; i++) {
        final uChispa = (tCurva - i * 0.022).clamp(0.0, 1.0);
        final base = puntoEnTrayectoria(uChispa);
        final dx = math.sin(i * 4.7 + progreso * 20) * (12 + i * 2.4);
        final dy = math.cos(i * 3.3 + progreso * 16) * (12 + i * 2.0);
        final alpha = (1 - i / 19).clamp(0.0, 1.0);
        canvas.drawCircle(
          base.translate(dx, dy),
          1.8 + (i % 3) * 1.1,
          Paint()
            ..color = (i.isEven ? colorPrincipal : Colors.white).withValues(
              alpha: alpha,
            ),
        );
      }

      // Destello de la cabeza con estrella de 4 puntas alargada
      canvas.drawCircle(
        cabeza,
        44,
        Paint()
          ..color = colorPrincipal.withValues(alpha: 0.72)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
      );
      canvas.drawCircle(cabeza, 14, Paint()..color = Colors.white);

      final cruz =
          Path()
            ..moveTo(cabeza.dx, cabeza.dy - 62)
            ..quadraticBezierTo(cabeza.dx, cabeza.dy, cabeza.dx + 62, cabeza.dy)
            ..quadraticBezierTo(cabeza.dx, cabeza.dy, cabeza.dx, cabeza.dy + 62)
            ..quadraticBezierTo(cabeza.dx, cabeza.dy, cabeza.dx - 62, cabeza.dy)
            ..quadraticBezierTo(cabeza.dx, cabeza.dy, cabeza.dx, cabeza.dy - 62)
            ..close();
      canvas.drawPath(
        cruz,
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
    }

    // Fase 2 (0.64 -> 1.0): Estrella de impacto + Doble onda expansiva dorada
    if (progreso >= 0.64) {
      final tExp = ((progreso - 0.64) / 0.36).clamp(0.0, 1.0);
      final tEase = Curves.easeOutQuart.transform(tExp);
      final centro = Offset(w * 0.50, h * 0.50);
      final radioMax = math.sqrt(w * w + h * h) * 0.78;

      // Estrella gigante de 4 puntas expandiéndose
      final rPunta = radioMax * (0.25 + tEase * 0.95);
      final estrellaImpacto =
          Path()
            ..moveTo(centro.dx, centro.dy - rPunta)
            ..quadraticBezierTo(
              centro.dx,
              centro.dy,
              centro.dx + rPunta,
              centro.dy,
            )
            ..quadraticBezierTo(
              centro.dx,
              centro.dy,
              centro.dx,
              centro.dy + rPunta,
            )
            ..quadraticBezierTo(
              centro.dx,
              centro.dy,
              centro.dx - rPunta,
              centro.dy,
            )
            ..quadraticBezierTo(
              centro.dx,
              centro.dy,
              centro.dx,
              centro.dy - rPunta,
            )
            ..close();
      canvas.drawPath(
        estrellaImpacto,
        Paint()
          ..color = colorPrincipal.withValues(
            alpha: (0.65 * (1 - tExp * 0.4)).clamp(0, 1),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );

      // Dos anillos expansivos desfasados
      canvas.drawCircle(
        centro,
        radioMax * tEase,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20 * (1 - tExp) + 2
          ..color = colorPrincipal.withValues(
            alpha: (1 - tExp * 0.65).clamp(0, 1),
          ),
      );
      canvas.drawCircle(
        centro,
        radioMax * (tEase * 0.72),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10 * (1 - tExp) + 1
          ..color = Colors.white.withValues(
            alpha: (0.85 * (1 - tExp)).clamp(0, 1),
          ),
      );

      // Resplandor final dorado-blanco
      canvas.drawCircle(
        centro,
        radioMax * tExp * 1.2,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: (0.98 * tExp).clamp(0, 1)),
              colorPrincipal.withValues(alpha: (0.88 * tExp).clamp(0, 1)),
              colorPrincipal.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: centro, radius: radioMax)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PintorMeteoroDeseo oldDelegate) =>
      oldDelegate.progreso != progreso || oldDelegate.esJackpot != esJackpot;
}

// ═════════════════════ EFECTOS PARA TARJETAS (EXPLOSIÓN + FOIL HOLOGRÁFICO) ═════════════════════

class _PintorExplosionTarjeta extends CustomPainter {
  final double progreso;
  final Color color;
  final bool esDorada;

  const _PintorExplosionTarjeta({
    required this.progreso,
    required this.color,
    required this.esDorada,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progreso <= 0.0 || progreso >= 1.0) return;
    final centro = size.center(Offset.zero);
    final tEase = Curves.easeOutCubic.transform(progreso);
    final alpha = (1.0 - progreso).clamp(0.0, 1.0);
    final radioMax = size.width * (esDorada ? 1.05 : 0.85);

    // Anillo expansivo
    canvas.drawCircle(
      centro,
      radioMax * tEase,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (esDorada ? 6.0 : 3.5) * alpha
        ..color = (esDorada ? const Color(0xFFFFE57F) : color).withValues(
          alpha: alpha * 0.9,
        ),
    );

    // Partículas en estrella saliendo desde el borde de la tarjeta
    final n = esDorada ? 14 : 10;
    for (int i = 0; i < n; i++) {
      final ang = i * (2 * math.pi / n) + 0.2;
      final dist = size.width * 0.25 + radioMax * 0.85 * tEase;
      final pt = Offset(
        centro.dx + math.cos(ang) * dist,
        centro.dy + math.sin(ang) * dist,
      );
      final r = (esDorada ? 5.2 : 3.6) * alpha;
      canvas.drawCircle(
        pt,
        r,
        Paint()
          ..color = (i.isEven ? Colors.white : color).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PintorExplosionTarjeta oldDelegate) =>
      oldDelegate.progreso != progreso ||
      oldDelegate.color != color ||
      oldDelegate.esDorada != esDorada;
}

class _PintorBrilloFoil extends CustomPainter {
  final double t;
  final Color color;
  final bool intenso;

  const _PintorBrilloFoil({
    required this.t,
    required this.color,
    required this.intenso,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Barrido diagonal holográfico
    final fase = (t * 1.4) % 1.0;
    final x = -w * 0.8 + (w * 2.6) * fase;
    final banda =
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + w * 0.32, 0)
          ..lineTo(x - w * 0.18, h)
          ..lineTo(x - w * 0.50, h)
          ..close();

    canvas.drawPath(
      banda,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            (intenso ? const Color(0xFFFFF59D) : Colors.white).withValues(
              alpha: intenso ? 0.34 : 0.18,
            ),
            color.withValues(alpha: intenso ? 0.24 : 0.10),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(x - w * 0.5, 0, w * 0.9, h)),
    );

    // Chispitas flotando dentro de las cartas Épicas/Doradas
    if (intenso) {
      for (int i = 0; i < 6; i++) {
        final py = h * (1.0 - ((t + i * 0.17) % 1.0));
        final px = w * (0.14 + ((i * 37) % 72) / 100);
        final alpha = math.sin(((t + i * 0.17) % 1.0) * math.pi) * 0.85;
        canvas.drawCircle(
          Offset(px, py),
          1.8 + (i % 2),
          Paint()
            ..color = const Color(
              0xFFFFE57F,
            ).withValues(alpha: alpha.clamp(0.0, 1.0)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorBrilloFoil oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.color != color ||
      oldDelegate.intenso != intenso;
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
    final pintura = Paint()..color = color.withValues(alpha: 0.24);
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
      155,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.62), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: 155)),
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

// ═══════════════════════ TARJETAS (RULETA, GIRO 3D ANIMADO Y COLECCIÓN) ═══════════════════════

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

class _TarjetaDropAnimada extends StatefulWidget {
  final _ResultadoTirada resultado;
  final bool revelado;
  final int indice;
  final Animation<double> reloj;
  final double ancho;
  final VoidCallback onTap;

  const _TarjetaDropAnimada({
    super.key,
    required this.resultado,
    required this.revelado,
    required this.indice,
    required this.reloj,
    required this.ancho,
    required this.onTap,
  });

  @override
  State<_TarjetaDropAnimada> createState() => _TarjetaDropAnimadaState();
}

class _TarjetaDropAnimadaState extends State<_TarjetaDropAnimada>
    with TickerProviderStateMixin {
  late final AnimationController _entradaCtrl;
  late final AnimationController _giroCtrl;
  late final AnimationController _explosionCtrl;

  @override
  void initState() {
    super.initState();
    _entradaCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _giroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 640),
      value: widget.revelado ? 1.0 : 0.0,
    );
    _explosionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    // Entrada escalonada en cascada
    Future.delayed(Duration(milliseconds: 85 * widget.indice), () {
      if (mounted) _entradaCtrl.forward();
    });
  }

  @override
  void didUpdateWidget(covariant _TarjetaDropAnimada oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.revelado && widget.revelado) {
      _giroCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 230), () {
        if (mounted) _explosionCtrl.forward(from: 0);
      });
    } else if (oldWidget.revelado && !widget.revelado) {
      _giroCtrl.value = 0;
      _explosionCtrl.value = 0;
    }
  }

  @override
  void dispose() {
    _entradaCtrl.dispose();
    _giroCtrl.dispose();
    _explosionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.resultado.skin.rareza.color;
    final bool esDorada = widget.resultado.esDorado;
    final bool esAlta =
        widget.resultado.skin.rareza.index >= Rareza.epica.index;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _entradaCtrl,
          _giroCtrl,
          _explosionCtrl,
          widget.reloj,
        ]),
        builder: (context, _) {
          final double tEntrada = Curves.easeOutBack.transform(
            _entradaCtrl.value,
          );
          final double tGiro = Curves.easeInOutBack.transform(_giroCtrl.value);
          final double anguloY = tGiro * math.pi;
          final bool mostrarFrente = _giroCtrl.value >= 0.48;
          final double pulso =
              0.5 +
              0.5 * math.sin(widget.reloj.value * 2 * math.pi + widget.indice);
          final double levitar =
              mostrarFrente
                  ? 0.0
                  : math.sin(widget.reloj.value * 2 * math.pi + widget.indice) *
                      3.5;

          // Pequeño zoom dramático en la mitad del giro
          final double escalaGiro =
              1.0 +
              math.sin(_giroCtrl.value * math.pi) * (esDorada ? 0.18 : 0.10);

          return Opacity(
            opacity: _entradaCtrl.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1 - tEntrada) * 46 + levitar),
              child: Transform.scale(
                scale: (0.65 + 0.35 * tEntrada) * escalaGiro,
                child: SizedBox(
                  width: widget.ancho + 14,
                  height: 194,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Rayos dorados giratorios detrás de tarjetas 5 Estrellas
                      if (esDorada)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _PintorRayos(
                                const Color(0xFFFFD700),
                                widget.reloj.value,
                              ),
                            ),
                          ),
                        ),

                      // Onda expansiva y chispas al voltearse la tarjeta
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _PintorExplosionTarjeta(
                              progreso: _explosionCtrl.value,
                              color: color,
                              esDorada: esDorada,
                            ),
                          ),
                        ),
                      ),

                      // Cuerpo principal de la tarjeta con perspectiva 3D
                      Transform(
                        alignment: Alignment.center,
                        transform:
                            Matrix4.identity()
                              ..setEntry(3, 2, 0.0016)
                              ..rotateY(anguloY),
                        child: Transform(
                          alignment: Alignment.center,
                          transform:
                              mostrarFrente
                                  ? Matrix4.rotationY(math.pi)
                                  : Matrix4.identity(),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: widget.ancho,
                              height: 180,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors:
                                      mostrarFrente
                                          ? [
                                            const Color(0xFF2B195C),
                                            color.withValues(
                                              alpha: esDorada ? 0.68 : 0.44,
                                            ),
                                          ]
                                          : [
                                            const Color(0xFF1D1040),
                                            color.withValues(
                                              alpha:
                                                  esDorada
                                                      ? (0.42 + pulso * 0.25)
                                                      : 0.26,
                                            ),
                                          ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      esDorada
                                          ? const Color(0xFFFFE57F)
                                          : color,
                                  width:
                                      esDorada
                                          ? 3.0
                                          : (mostrarFrente ? 2.2 : 1.8),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(
                                      alpha:
                                          esDorada
                                              ? (0.60 + pulso * 0.35)
                                              : (mostrarFrente ? 0.52 : 0.30),
                                    ),
                                    blurRadius:
                                        esDorada ? (20 + pulso * 10) : 12,
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child:
                                        mostrarFrente
                                            ? _frenteTarjeta(color, esDorada)
                                            : _reversoTarjeta(
                                              color,
                                              esDorada,
                                              pulso,
                                            ),
                                  ),
                                  // Barrido foil holográfico por encima
                                  if (esAlta || !mostrarFrente)
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: CustomPaint(
                                          painter: _PintorBrilloFoil(
                                            t:
                                                (widget.reloj.value +
                                                    widget.indice * 0.19) %
                                                1.0,
                                            color: color,
                                            intenso: esDorada,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _frenteTarjeta(Color color, bool esDorada) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (esDorada)
              const Text('🌟', style: TextStyle(fontSize: 12))
            else
              Text(
                widget.resultado.skin.universo.emoji,
                style: const TextStyle(fontSize: 11),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color:
                    widget.resultado.esNuevo
                        ? colorAmarilloTese
                        : const Color(0xFF00E5A3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.resultado.esNuevo
                    ? 'NUEVO'
                    : '+${widget.resultado.puntosReembolso} pts',
                style: GoogleFonts.poppins(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF150A30),
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: PatoVista(
            skin: widget.resultado.skin,
            reloj: widget.reloj,
            tamano: 86,
          ),
        ),
        Text(
          widget.resultado.skin.nombre,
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
          esDorada
              ? '★ ${widget.resultado.skin.rareza.nombre.toUpperCase()} ★'
              : widget.resultado.skin.rareza.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 8.6,
            fontWeight: FontWeight.w900,
            color: esDorada ? const Color(0xFFFFE57F) : color,
          ),
        ),
      ],
    );
  }

  Widget _reversoTarjeta(Color color, bool esDorada, double pulso) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.scale(
          scale: 0.92 + pulso * 0.12,
          child: CustomPaint(
            size: const Size(48, 62),
            painter: _PintorHuevoRuptura(
              grietas: esDorada ? 0.65 : 0.25,
              apertura: 0.0,
              colorAcento: color,
              colorLuzInterna: esDorada ? const Color(0xFFFFE57F) : color,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          esDorada
              ? '★ 5 ESTRELLAS ★'
              : widget.resultado.skin.rareza.nombre.toUpperCase(),
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 9.2,
            fontWeight: FontWeight.w900,
            color: esDorada ? const Color(0xFFFFE57F) : color,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          esDorada ? '¡Toca para revelar!' : 'Toca para girar',
          style: GoogleFonts.poppins(fontSize: 9.2, color: Colors.white70),
        ),
      ],
    );
  }
}

// ═════════════════════ SPOTLIGHT 5 ESTRELLAS (ESTILO GENSHIN IMPACT) ═════════════════════

class _SpotlightCincoEstrellas extends StatefulWidget {
  final _ResultadoTirada resultado;
  final Animation<double> reloj;

  const _SpotlightCincoEstrellas({
    required this.resultado,
    required this.reloj,
  });

  @override
  State<_SpotlightCincoEstrellas> createState() =>
      _SpotlightCincoEstrellasState();
}

class _SpotlightCincoEstrellasState extends State<_SpotlightCincoEstrellas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final ConfettiController _confeti;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..forward();
    _confeti = ConfettiController(duration: const Duration(seconds: 3));

    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        HapticFeedback.vibrate();
        _confeti.play();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _confeti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pato = widget.resultado.skin;
    final color = pato.rareza.color;
    final bool esJackpot = pato.rareza == Rareza.jackpot;

    return Material(
      color: Colors.black.withValues(alpha: 0.90),
      child: GestureDetector(
        onTap: () {
          if (_ctrl.value > 0.55) Navigator.pop(context);
        },
        child: Stack(
          children: [
            // Rayos dorados de fondo
            Positioned.fill(
              child: AnimatedBuilder(
                animation: widget.reloj,
                builder:
                    (_, __) => CustomPaint(
                      painter: _PintorRayos(color, widget.reloj.value),
                    ),
              ),
            ),

            // Contenido animado: Silueta -> Destello -> Revelación + 5 Estrellas
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([_ctrl, widget.reloj]),
                builder: (_, __) {
                  final v = _ctrl.value;
                  final bool esSilueta = v < 0.38;
                  final double escalaPato =
                      esSilueta
                          ? 0.55 + (v / 0.38) * 0.45
                          : 0.92 +
                              Curves.elasticOut.transform(
                                    ((v - 0.38) / 0.45).clamp(0.0, 1.0),
                                  ) *
                                  0.18;
                  final double opTexto = ((v - 0.42) / 0.25).clamp(0.0, 1.0);
                  final double flash =
                      (v >= 0.34 && v <= 0.50)
                          ? math.sin(((v - 0.34) / 0.16) * math.pi)
                          : 0.0;

                  final patoWidget = PatoVista(
                    skin: pato,
                    reloj: widget.reloj,
                    tamano: 235,
                  );

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Opacity(
                              opacity: opTexto,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: color, width: 1.5),
                                ),
                                child: Text(
                                  esJackpot
                                      ? '🎰 JACKPOT SUPREMO 0.01% 🎰'
                                      : '✨ REVELACIÓN LEGENDARIA ✨',
                                  style: GoogleFonts.poppins(
                                    color: color,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Patito (silueta primero, luego full HD con brillo)
                            Transform.scale(
                              scale: escalaPato,
                              child:
                                  esSilueta
                                      ? ColorFiltered(
                                        colorFilter: const ColorFilter.mode(
                                          Color(0xFF14092E),
                                          BlendMode.srcIn,
                                        ),
                                        child: patoWidget,
                                      )
                                      : patoWidget,
                            ),
                            const SizedBox(height: 10),

                            // 5 Estrellas apareciendo una por una
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (i) {
                                final inicio = 0.44 + i * 0.08;
                                final tEstrella = ((v - inicio) / 0.16).clamp(
                                  0.0,
                                  1.0,
                                );
                                final esc = Curves.elasticOut.transform(
                                  tEstrella,
                                );
                                return Transform.scale(
                                  scale: esc,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 32,
                                      color:
                                          esJackpot
                                              ? const Color(0xFF00F5D4)
                                              : const Color(0xFFFFD700),
                                      shadows: [
                                        Shadow(color: color, blurRadius: 16),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 12),

                            Opacity(
                              opacity: opTexto,
                              child: Column(
                                children: [
                                  Text(
                                    pato.nombre,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    pato.frase,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          widget.resultado.esNuevo
                                              ? colorAmarilloTese
                                              : const Color(0xFF00E5A3),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Text(
                                      widget.resultado.esNuevo
                                          ? '¡NUEVO Y EQUIPADO!'
                                          : 'Repetido · +${widget.resultado.puntosReembolso} pts (60%)',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF150A30),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: color,
                                      foregroundColor: const Color(0xFF150A30),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 36,
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(26),
                                      ),
                                    ),
                                    child: Text(
                                      'Continuar',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Flash dorado al revelarse la silueta
                      if (flash > 0.01)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              color: const Color(
                                0xFFFFF8DC,
                              ).withValues(alpha: (flash * 0.85).clamp(0, 1)),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            Align(
              alignment: const Alignment(0, -0.3),
              child: IgnorePointer(
                child: ConfettiWidget(
                  confettiController: _confeti,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  numberOfParticles: 85,
                  gravity: 0.22,
                  colors: [
                    color,
                    Colors.white,
                    const Color(0xFFFFD700),
                    const Color(0xFFFF4D8D),
                  ],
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

enum _Fase {
  reposo,
  abriendo,
  deseoEstelar,
  girando,
  revelado,
  reveladoMultiple,
}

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
  late CategoriaHuevo _categoriaActual;
  int _cantidadTirada = 1; // 1, 3 o 5
  final math.Random _azar = math.Random();

  late final AnimationController _reloj;
  late final AnimationController _huevoCtrl;
  late final AnimationController _pokeCtrl;
  late final AnimationController _meteoroCtrl;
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
    _categoriaActual = _categoriasDisponibles.first;
    _reloj = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _huevoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1850),
    );
    _pokeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _meteoroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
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
    _huevoCtrl.dispose();
    _pokeCtrl.dispose();
    _meteoroCtrl.dispose();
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

  List<PatoSkin> _poolParaCategoria(CategoriaHuevo cat) {
    Iterable<PatoSkin> base = _catalogoActivoEnMaquina;
    if (cat.universo != null) {
      base = base.where((p) => p.universo == cat.universo);
    }
    if (cat.soloNoComunes) {
      base = base.where((p) => p.rareza != Rareza.comun);
    }
    return base.toList();
  }

  List<CategoriaHuevo> get _categoriasDisponibles {
    return _catalogoCategorias
        .where((c) => _poolParaCategoria(c).isNotEmpty)
        .toList();
  }

  int get _costoTotalActual => _categoriaActual.costo * _cantidadTirada;

  bool get _hayPremioDorado => _resultados.any((r) => r.esDorado);

  bool get _hayJackpot =>
      _resultados.any((r) => r.skin.rareza == Rareza.jackpot);

  Color get _colorBrilloMaximoResultados {
    if (_resultados.isEmpty) return colorAmarilloTese;
    final mejor = _resultados
        .map((r) => r.skin.rareza)
        .reduce((a, b) => a.index >= b.index ? a : b);
    return mejor.color;
  }

  PatoSkin _sortearSkin(CategoriaHuevo cat, {Rareza? minima}) {
    List<PatoSkin> pool = _poolParaCategoria(cat);
    if (pool.isEmpty) pool = _catalogoActivoEnMaquina;

    if (minima != null) {
      final filtrados =
          pool.where((s) => s.rareza.index >= minima.index).toList();
      if (filtrados.isNotEmpty) {
        pool = filtrados;
      }
    }

    final Map<Rareza, List<PatoSkin>> porRareza = {};
    for (final s in pool) {
      porRareza.putIfAbsent(s.rareza, () => []).add(s);
    }

    double totalPeso = 0;
    for (final r in porRareza.keys) {
      totalPeso += (cat.pesosRareza[r] ?? r.pesoDecimal);
    }

    if (totalPeso <= 0) {
      return pool[_azar.nextInt(pool.length)];
    }

    double tirada = _azar.nextDouble() * totalPeso;
    for (final entry in porRareza.entries) {
      final peso = cat.pesosRareza[entry.key] ?? entry.key.pesoDecimal;
      if (tirada < peso) {
        final candidatos = entry.value;
        return candidatos[_azar.nextInt(candidatos.length)];
      }
      tirada -= peso;
    }

    return pool[_azar.nextInt(pool.length)];
  }

  void _prepararCinta(PatoSkin ganador, CategoriaHuevo cat) {
    const total = 60;
    _indiceGanador = 50 + _azar.nextInt(4);
    _itemsCinta = List.generate(
      total,
      (i) => i == _indiceGanador ? ganador : _sortearSkin(cat),
    );
    _indiceMarcador.value = -1;
  }

  void _tocarHuevoLobby() {
    if (_fase != _Fase.reposo) return;
    HapticFeedback.selectionClick();
    _pokeCtrl.forward(from: 0);
  }

  Future<void> _abrirHuevitos() async {
    final costoTotal = _costoTotalActual;
    if (_fase != _Fase.reposo || _puntos < costoTotal) return;
    HapticFeedback.mediumImpact();

    final cat = _categoriaActual;
    final int n = _cantidadTirada;
    final List<_ResultadoTirada> nuevosResultados = [];
    int totalReembolso = 0;
    PatoSkin? mejorNuevo;

    for (var i = 0; i < n; i++) {
      final Rareza? minima =
          (n == 5 && i == n - 1) ? cat.rarezaGarantizadaX5 : null;
      final PatoSkin ganador = _sortearSkin(cat, minima: minima);
      final int vecesPrevias = _coleccion[ganador.id] ?? 0;
      final int vecesAhora = vecesPrevias + 1;
      _coleccion[ganador.id] = vecesAhora;

      final bool esNuevo = vecesPrevias == 0;
      final int reembolso = esNuevo ? 0 : cat.reembolsoRepetido;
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
    final bool salioDorado = nuevosResultados.any((r) => r.esDorado);

    if (n == 1 && !salioDorado) {
      _prepararCinta(nuevosResultados.first.skin, cat);
    }

    setState(() {
      _puntos -= gastoNeto;
      _resultados = nuevosResultados;
      _fase = _Fase.abriendo;
    });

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

    // Vibraciones de grietas + golpe fuerte justo al reventar los cascarones
    for (var i = 0; i < 4; i++) {
      Future.delayed(
        Duration(milliseconds: 240 * i),
        HapticFeedback.lightImpact,
      );
    }
    Future.delayed(const Duration(milliseconds: 1120), () {
      if (mounted) HapticFeedback.heavyImpact();
    });

    await _huevoCtrl.forward(from: 0);
    if (!mounted) return;

    // ✨ SI SALIÓ LEGENDARIA O JACKPOT -> CINEMÁTICA DORADA ESTILO GENSHIN IMPACT
    if (salioDorado) {
      setState(() => _fase = _Fase.deseoEstelar);
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 1480), () {
        if (mounted) HapticFeedback.vibrate();
      });
      await _meteoroCtrl.forward(from: 0);
      if (!mounted) return;
      await _destelloCtrl.forward(from: 0);
      if (!mounted) return;
      if (n == 1) {
        _revelarUno();
        _destelloCtrl.reverse();
      } else {
        setState(() => _fase = _Fase.reveladoMultiple);
        _destelloCtrl.reverse();
        _confeti.play();
      }
      return;
    }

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
      duration: const Duration(milliseconds: 6000),
      curve: Curves.easeOutQuart,
    );
    _cinta.removeListener(_alMoverCinta);
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 350));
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

  void _mostrarSpotlightCincoEstrellas(_ResultadoTirada res) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder:
          (_, __, ___) =>
              _SpotlightCincoEstrellas(resultado: res, reloj: _reloj),
      transitionBuilder:
          (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    );
  }

  void _revelarTarjetaMultiple(int index) {
    final res = _resultados[index];
    if (res.revelado) {
      _inspeccionarPato(res.skin, res.vecesTotal);
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      res.revelado = true;
    });

    if (res.esDorado) {
      Future.delayed(const Duration(milliseconds: 320), () {
        if (mounted) _mostrarSpotlightCincoEstrellas(res);
      });
    } else if (res.skin.rareza.index >= Rareza.epica.index) {
      HapticFeedback.heavyImpact();
      _confeti.play();
    }
  }

  Future<void> _revelarTodasMultiples() async {
    final List<int> pendientes = [];
    for (int i = 0; i < _resultados.length; i++) {
      if (!_resultados[i].revelado) pendientes.add(i);
    }
    if (pendientes.isEmpty) return;

    _ResultadoTirada? doradaDestacada;
    for (final idx in pendientes) {
      if (!mounted) return;
      final res = _resultados[idx];
      if (res.esDorado &&
          (doradaDestacada == null ||
              res.skin.rareza.index > doradaDestacada.skin.rareza.index)) {
        doradaDestacada = res;
      }
      HapticFeedback.selectionClick();
      setState(() {
        res.revelado = true;
      });
      await Future.delayed(const Duration(milliseconds: 140));
    }

    if (!mounted) return;
    if (doradaDestacada != null) {
      await Future.delayed(const Duration(milliseconds: 220));
      if (mounted) _mostrarSpotlightCincoEstrellas(doradaDestacada);
    } else if (_resultados.any(
      (r) => r.skin.rareza.index >= Rareza.epica.index,
    )) {
      _confeti.play();
    }
  }

  void _volverAlLobby() {
    _huevoCtrl.value = 0;
    _meteoroCtrl.value = 0;
    _destelloCtrl.value = 0;
    _indiceMarcador.value = -1;
    setState(() {
      _fase = _Fase.reposo;
      _resultados = [];
    });
  }

  void _mostrarProbabilidadesCategoria(CategoriaHuevo cat) {
    HapticFeedback.selectionClick();
    final pool = _poolParaCategoria(cat);
    final Map<Rareza, int> conteos = {};
    for (final s in pool) {
      conteos[s.rareza] = (conteos[s.rareza] ?? 0) + 1;
    }
    double sumaActiva = 0;
    for (final r in conteos.keys) {
      sumaActiva += cat.pesosRareza[r] ?? r.pesoDecimal;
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
                  '${cat.emoji} ${cat.nombre}',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${pool.length} patitos disponibles · Repetido devuelve 60% (+${cat.reembolsoRepetido} pts)',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 14),
                ...Rareza.values.where((r) => (conteos[r] ?? 0) > 0).map((r) {
                  final peso = cat.pesosRareza[r] ?? r.pesoDecimal;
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
                      color: cat.colorPrimario.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    '✨ Bono x5: Al romper 5 huevitos juntos, al menos 1 patito será ${cat.rarezaGarantizadaX5.nombre} o superior.',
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
            '🔒 Pato misterioso de "${skin.universo.nombre}". ¡Sigue rompiendo huevitos!',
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
            : _categoriaActual.colorPrimario;

    final bool puedeVerColeccion =
        _fase == _Fase.reposo ||
        _fase == _Fase.revelado ||
        _fase == _Fase.reveladoMultiple;

    final bool enCinematica = _fase == _Fase.deseoEstelar;

    final int particulas =
        (rarezaDestacada == Rareza.legendaria ||
                rarezaDestacada == Rareza.jackpot)
            ? 95
            : (rarezaDestacada != null && rarezaDestacada.index >= 2 ? 45 : 25);

    return Scaffold(
      backgroundColor: _fondoArcadeAbajo,
      extendBodyBehindAppBar: true,
      appBar:
          enCinematica
              ? null
              : AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                iconTheme: const IconThemeData(color: Colors.white),
                title: Text(
                  'Multiverso Gachapón 🥚',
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
                  colors:
                      enCinematica
                          ? const [
                            Color(0xFF140B33),
                            Color(0xFF070316),
                            Color(0xFF020108),
                          ]
                          : [
                            colorAcento.withValues(alpha: 0.40),
                            _fondoArcadeArriba,
                            _fondoArcadeAbajo,
                          ],
                ),
              ),
            ),
          ),
          if (!enCinematica)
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
          if (enCinematica)
            Positioned.fill(child: _vistaDeseoEstelar())
          else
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
                      child: Container(
                        color:
                            _hayPremioDorado
                                ? const Color(0xFFFFF8DC)
                                : Colors.white,
                      ),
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

  Widget _vistaDeseoEstelar() {
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _meteoroCtrl,
            builder:
                (_, __) => CustomPaint(
                  painter: _PintorMeteoroDeseo(_meteoroCtrl.value, _hayJackpot),
                ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.74),
          child: AnimatedBuilder(
            animation: _meteoroCtrl,
            builder: (_, __) {
              final op = ((_meteoroCtrl.value - 0.20) * 3.0).clamp(0.0, 1.0);
              return Opacity(
                opacity: op,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _hayJackpot
                          ? '🎰 ¡JACKPOT CÓSMICO 0.01%! 🎰'
                          : '✨ ¡DESTELLO DORADO 5 ESTRELLAS! ✨',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color:
                            _hayJackpot
                                ? const Color(0xFF00F5D4)
                                : const Color(0xFFFFE57F),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Un patito legendario está cayendo al campus...',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _contenido(Color colorAcento) {
    switch (_fase) {
      case _Fase.reposo:
      case _Fase.abriendo:
        return KeyedSubtree(
          key: const ValueKey('lobby_huevos'),
          child: _vistaLobbyHuevos(colorAcento),
        );
      case _Fase.deseoEstelar:
        return const SizedBox.shrink();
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

  Widget _vistaLobbyHuevos(Color colorAcento) {
    final categorias = _categoriasDisponibles;
    final int costoTotal = _costoTotalActual;
    final bool alcanza = _puntos >= costoTotal;
    final bool reposo = _fase == _Fase.reposo;
    final int totalEnCategoria = _poolParaCategoria(_categoriaActual).length;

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

        // CARRUSEL DE CATEGORÍAS DE HUEVITOS
        SizedBox(
          height: 86,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categorias.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final cat = categorias[idx];
              final bool sel = cat.id == _categoriaActual.id;
              return GestureDetector(
                onTap: () {
                  if (!reposo) return;
                  HapticFeedback.selectionClick();
                  setState(() => _categoriaActual = cat);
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
                                cat.colorPrimario.withValues(alpha: 0.35),
                                cat.colorSecundario.withValues(alpha: 0.65),
                              ],
                            )
                            : null,
                    color: sel ? null : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: sel ? cat.colorPrimario : Colors.white12,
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
                          Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  sel
                                      ? cat.colorPrimario
                                      : Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${cat.costo} pts',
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
                        cat.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        cat.subtitulo,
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

        // ESCENARIO DE HUEVITOS CON TRANSICIÓN ELÁSTICA (1, 3 o 5 HUEVITOS)
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: _tocarHuevoLobby,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                transitionBuilder:
                    (child, anim) => ScaleTransition(
                      scale: CurvedAnimation(
                        parent: anim,
                        curve: Curves.easeOutBack,
                      ),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                child: KeyedSubtree(
                  key: ValueKey('huevos_$_cantidadTirada'),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([
                      _reloj,
                      _huevoCtrl,
                      _pokeCtrl,
                    ]),
                    builder: (context, _) {
                      return _escenarioHuevos(
                        _reloj.value,
                        _huevoCtrl.value,
                        _pokeCtrl.value,
                        colorAcento,
                      );
                    },
                  ),
                ),
              ),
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
                  '$totalEnCategoria skins · Repetido devuelve 60% (+${_categoriaActual.reembolsoRepetido} pts)',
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
                onTap: () => _mostrarProbabilidadesCategoria(_categoriaActual),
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

        // SELECTOR DE CANTIDAD (1, 3 o 5 HUEVITOS)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children:
                const [1, 3, 5].map((cant) {
                  final bool activo = _cantidadTirada == cant;
                  final int precioCant = _categoriaActual.costo * cant;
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
                                    ? '🥚 x1'
                                    : (cant == 5 ? '🥚 x5 ★' : '🥚 x3'),
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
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

        // BOTÓN PRINCIPAL
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: (reposo && alcanza) ? _abrirHuevitos : null,
              icon: const Icon(Icons.egg_alt_rounded, size: 22),
              label: Text(
                _cantidadTirada == 1
                    ? 'Romper Huevito · $costoTotal pts'
                    : 'Romper $_cantidadTirada Huevitos · $costoTotal pts',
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
                  ? 'Bono x5: mínimo 1 ${_categoriaActual.rarezaGarantizadaX5.nombre}+ garantizado ✨'
                  : (_cantidadTirada == 3
                      ? 'Se rompen los 3 huevitos y revelas sus tarjetas en 3D'
                      : 'Toca el huevito o rómpelo para girar la ruleta'))
              : 'Te faltan ${costoTotal - _puntos} pts. ¡Haz pedidos en cafetería para ganar más!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _escenarioHuevos(
    double t,
    double progresoRuptura,
    double poke,
    Color colorAcento,
  ) {
    final Color luzInterna =
        _fase == _Fase.abriendo
            ? _colorBrilloMaximoResultados
            : colorAmarilloTese;

    if (_cantidadTirada == 1) {
      return _huevoAnimado(
        t: t,
        progresoGlobal: progresoRuptura,
        poke: poke,
        colorAcento: colorAcento,
        colorLuzInterna: luzInterna,
        ancho: 148,
        alto: 194,
        desfase: 0.0,
        retrasoRuptura: 0.0,
        mostrarEmoji: true,
      );
    }

    if (_cantidadTirada == 3) {
      return SizedBox(
        width: 320,
        height: 230,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 12,
              bottom: 16,
              child: _huevoAnimado(
                t: t,
                progresoGlobal: progresoRuptura,
                poke: poke,
                colorAcento: colorAcento,
                colorLuzInterna:
                    _resultados.isNotEmpty
                        ? _resultados[0].skin.rareza.color
                        : luzInterna,
                ancho: 94,
                alto: 124,
                desfase: 0.33,
                retrasoRuptura: 0.0,
                inclinacionBase: -0.10,
              ),
            ),
            Positioned(
              right: 12,
              bottom: 16,
              child: _huevoAnimado(
                t: t,
                progresoGlobal: progresoRuptura,
                poke: poke,
                colorAcento: colorAcento,
                colorLuzInterna:
                    _resultados.length > 2
                        ? _resultados[2].skin.rareza.color
                        : luzInterna,
                ancho: 94,
                alto: 124,
                desfase: 0.66,
                retrasoRuptura: 0.10,
                inclinacionBase: 0.10,
              ),
            ),
            Positioned(
              top: 10,
              child: _huevoAnimado(
                t: t,
                progresoGlobal: progresoRuptura,
                poke: poke,
                colorAcento: colorAcento,
                colorLuzInterna:
                    _resultados.length > 1
                        ? _resultados[1].skin.rareza.color
                        : luzInterna,
                ancho: 114,
                alto: 150,
                desfase: 0.0,
                retrasoRuptura: 0.05,
                mostrarEmoji: true,
              ),
            ),
          ],
        ),
      );
    }

    // 5 huevitos rompiéndose en cascada rápida
    return SizedBox(
      width: 340,
      height: 235,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 52,
            top: 6,
            child: _huevoAnimado(
              t: t,
              progresoGlobal: progresoRuptura,
              poke: poke,
              colorAcento: colorAcento,
              colorLuzInterna:
                  _resultados.isNotEmpty
                      ? _resultados[0].skin.rareza.color
                      : luzInterna,
              ancho: 80,
              alto: 106,
              desfase: 0.2,
              retrasoRuptura: 0.0,
              inclinacionBase: -0.08,
            ),
          ),
          Positioned(
            right: 52,
            top: 6,
            child: _huevoAnimado(
              t: t,
              progresoGlobal: progresoRuptura,
              poke: poke,
              colorAcento: colorAcento,
              colorLuzInterna:
                  _resultados.length > 1
                      ? _resultados[1].skin.rareza.color
                      : luzInterna,
              ancho: 80,
              alto: 106,
              desfase: 0.8,
              retrasoRuptura: 0.04,
              inclinacionBase: 0.08,
            ),
          ),
          Positioned(
            left: 8,
            bottom: 14,
            child: _huevoAnimado(
              t: t,
              progresoGlobal: progresoRuptura,
              poke: poke,
              colorAcento: colorAcento,
              colorLuzInterna:
                  _resultados.length > 2
                      ? _resultados[2].skin.rareza.color
                      : luzInterna,
              ancho: 88,
              alto: 116,
              desfase: 0.4,
              retrasoRuptura: 0.08,
              inclinacionBase: -0.12,
            ),
          ),
          Positioned(
            right: 8,
            bottom: 14,
            child: _huevoAnimado(
              t: t,
              progresoGlobal: progresoRuptura,
              poke: poke,
              colorAcento: colorAcento,
              colorLuzInterna:
                  _resultados.length > 3
                      ? _resultados[3].skin.rareza.color
                      : luzInterna,
              ancho: 88,
              alto: 116,
              desfase: 0.6,
              retrasoRuptura: 0.11,
              inclinacionBase: 0.12,
            ),
          ),
          Positioned(
            bottom: 4,
            child: _huevoAnimado(
              t: t,
              progresoGlobal: progresoRuptura,
              poke: poke,
              colorAcento: colorAcento,
              colorLuzInterna:
                  _resultados.length > 4
                      ? _resultados[4].skin.rareza.color
                      : luzInterna,
              ancho: 100,
              alto: 132,
              desfase: 0.0,
              retrasoRuptura: 0.14,
              mostrarEmoji: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _huevoAnimado({
    required double t,
    required double progresoGlobal,
    required double poke,
    required Color colorAcento,
    required Color colorLuzInterna,
    required double ancho,
    required double alto,
    required double desfase,
    required double retrasoRuptura,
    double inclinacionBase = 0.0,
    bool mostrarEmoji = false,
  }) {
    // Normalizar progreso individual del huevo con ligero desfase en cascada
    final double pLocal =
        progresoGlobal <= 0.0
            ? 0.0
            : ((progresoGlobal - retrasoRuptura) / (1.0 - retrasoRuptura))
                .clamp(0.0, 1.0);

    // 0.0 -> 0.60: grietas + temblor creciente | 0.60 -> 1.0: ¡se parte en dos!
    final double grietas = (pLocal / 0.60).clamp(0.0, 1.0);
    final double apertura =
        pLocal > 0.60 ? ((pLocal - 0.60) / 0.40).clamp(0.0, 1.0) : 0.0;

    final fase = (t + desfase) % 1.0;
    final double pokeWobble = math.sin(poke * math.pi * 4) * (1 - poke) * 0.18;
    final double pokeJump = -math.sin(poke * math.pi) * 10;

    final flotar = math.sin(fase * 2 * math.pi) * 7 * (1 - grietas) + pokeJump;
    final temblorX =
        apertura == 0
            ? math.sin(pLocal * math.pi * 26 + desfase * 7) * 6 * grietas
            : 0.0;
    final giro =
        inclinacionBase * (1 - grietas) +
        pokeWobble +
        (apertura == 0
            ? math.sin(pLocal * math.pi * 20 + desfase * 6) * 0.22 * grietas
            : 0.0) +
        math.sin(fase * 4 * math.pi) * 0.03 * (1 - grietas);

    // Squash & Stretch justo antes de reventar
    final double squashX =
        apertura == 0 ? 1.0 + math.sin(grietas * math.pi) * 0.12 : 1.0;
    final double squashY =
        apertura == 0
            ? 1.0 - math.sin(grietas * math.pi) * 0.06 + grietas * 0.12
            : 1.0;

    return Transform.translate(
      offset: Offset(temblorX, flotar),
      child: Transform.rotate(
        angle: giro,
        child: Transform.scale(
          scaleX: squashX,
          scaleY: squashY,
          child: SizedBox(
            width: ancho + 34,
            height: alto + 34,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: ancho * 0.9,
                  height: ancho * 0.9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (grietas > 0.2 ? colorLuzInterna : colorAcento)
                            .withValues(
                              alpha: ((0.28 + 0.45 * grietas) *
                                      (1 - apertura * 0.7))
                                  .clamp(0.0, 1.0),
                            ),
                        blurRadius: 42 + 34 * grietas,
                        spreadRadius: 6 + 14 * grietas,
                      ),
                    ],
                  ),
                ),
                CustomPaint(
                  size: Size(ancho, alto),
                  painter: _PintorHuevoRuptura(
                    grietas: grietas,
                    apertura: apertura,
                    colorAcento: colorAcento,
                    colorLuzInterna: colorLuzInterna,
                  ),
                ),
                if (mostrarEmoji && apertura == 0)
                  Padding(
                    padding: EdgeInsets.only(top: alto * 0.08),
                    child: Opacity(
                      opacity: (1 - grietas).clamp(0.0, 1.0),
                      child: Text(
                        _categoriaActual.emoji,
                        style: TextStyle(fontSize: ancho * 0.34),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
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
          '¡Abriendo ${_categoriaActual.nombre}!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '¿Qué patito saldrá del cascarón?',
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
            height: 270,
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
          if (res.esDorado) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 420 + i * 130),
                  curve: Curves.elasticOut,
                  builder:
                      (_, v, child) => Transform.scale(scale: v, child: child),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(
                      Icons.star_rounded,
                      size: 28,
                      color: color,
                      shadows: [Shadow(color: color, blurRadius: 14)],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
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
                  icon: const Icon(Icons.egg_alt_rounded),
                  label: Text(
                    alcanza ? 'Otro huevito' : 'Listo',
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
              ? '¡${_resultados.length} Huevitos Abiertos!'
              : (_hayPremioDorado
                  ? '🌟 ¡Hay una tarjeta DORADA 5★ aquí! 🌟'
                  : 'Toca cada tarjeta para girarla 🥚'),
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 18.5,
            fontWeight: FontWeight.w900,
            color:
                !todosRevelados && _hayPremioDorado
                    ? const Color(0xFFFFE57F)
                    : Colors.white,
          ),
        ),
        Text(
          todosRevelados
              ? '$totalNuevos nuevo(s)${totalReembolso > 0 ? ' · +$totalReembolso pts reembolsados (60%)' : ''}'
              : 'El resplandor anuncia la rareza del patito adentro',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color:
                todosRevelados && totalReembolso > 0
                    ? const Color(0xFF00E5A3)
                    : Colors.white70,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: List.generate(_resultados.length, (idx) {
                final res = _resultados[idx];
                return _TarjetaDropAnimada(
                  key: ValueKey('drop_${idx}_${res.skin.id}'),
                  resultado: res,
                  revelado: res.revelado,
                  indice: idx,
                  reloj: _reloj,
                  ancho: _resultados.length == 3 ? 110 : 104,
                  onTap: () => _revelarTarjetaMultiple(idx),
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
                          icon: const Icon(Icons.egg_alt_rounded),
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
