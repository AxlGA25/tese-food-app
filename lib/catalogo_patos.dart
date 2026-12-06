import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'colores.dart';

enum UniversoPato { tese, marvel, leyendas, especiales, temporal }

extension UniversoInfo on UniversoPato {
  String get nombre => switch (this) {
    UniversoPato.tese => 'Carreras TESE',
    UniversoPato.marvel => 'Héroes & Cómics',
    UniversoPato.leyendas => 'Anime & Ídolos',
    UniversoPato.especiales => 'Míticos & Clásicos',
    UniversoPato.temporal => 'Evento de Temporada',
  };

  String get emoji => switch (this) {
    UniversoPato.tese => '🎓',
    UniversoPato.marvel => '🕷️',
    UniversoPato.leyendas => '🎸',
    UniversoPato.especiales => '✨',
    UniversoPato.temporal => '🎄',
  };

  Color get colorTema => switch (this) {
    UniversoPato.tese => const Color(0xFF00E5A3),
    UniversoPato.marvel => const Color(0xFFFF3864),
    UniversoPato.leyendas => const Color(0xFFFFB800),
    UniversoPato.especiales => const Color(0xFFB56BFF),
    UniversoPato.temporal => const Color(0xFFFF7A00),
  };
}

enum Rareza { comun, rara, epica, mitica, legendaria, jackpot }

extension RarezaInfo on Rareza {
  String get nombre => switch (this) {
    Rareza.comun => 'Común',
    Rareza.rara => 'Rara',
    Rareza.epica => 'Épica',
    Rareza.mitica => 'Mítica',
    Rareza.legendaria => 'Legendaria',
    Rareza.jackpot => 'Jackpot Lotería',
  };

  Color get color => switch (this) {
    Rareza.comun => const Color(0xFF7AE582),
    Rareza.rara => const Color(0xFF38B6FF),
    Rareza.epica => const Color(0xFFB56BFF),
    Rareza.mitica => const Color(0xFFFF4D8D),
    Rareza.legendaria => const Color(0xFFFFD13B),
    Rareza.jackpot => const Color(0xFF00F5D4),
  };

  double get pesoDecimal => switch (this) {
    Rareza.comun => 41.0,
    Rareza.rara => 28.0,
    Rareza.epica => 17.0,
    Rareza.mitica => 9.9,
    Rareza.legendaria => 4.09,
    Rareza.jackpot => 0.01,
  };

  String get etiquetaPorcentaje => switch (this) {
    Rareza.comun => '41%',
    Rareza.rara => '28%',
    Rareza.epica => '17%',
    Rareza.mitica => '9.9%',
    Rareza.legendaria => '4.09%',
    Rareza.jackpot => '0.01% 🎰',
  };
}

enum Accesorio {
  ninguno,
  birrete,
  gorroChef,
  lentes,
  corona,
  casco,
  mago,
  auriculares,
  ninja,
  pirata,
  pilotoInsulini,
  spiderman,
  ironman,
  wolverine,
  deadpool,
  cascoIng,
  visorSistemas,
  visorMeca,
  lentesQuimica,
  bocchiRock,
  gojoAnime,
  saiyajin,
  venom,
  batman,
  streamerRgb,
  catrinaMuertos,
  panDeMuerto,
  renoNavidad,
  santaNavidad,
  // Nuevos accesorios
  ajolote,
  capibara,
  taquero,
  electronica,
  cazadorDemonios,
  sombreroPaja,
  capitanEscudo,
  munecoNieve,
  galletaJengibre,
  estrellaDeseo,
}

enum EfectoCuerpo { ninguno, galaxia, arcoiris, oro, diamante, jackpotEfecto }

class PatoSkin {
  final String id;
  final String nombre;
  final String frase;
  final Rareza rareza;
  final UniversoPato universo;
  final Color cuerpo;
  final Color? cuerpo2;
  final Color pico;
  final EfectoCuerpo efecto;
  final Accesorio accesorio;
  final bool esTemporada;
  final int? mesInicio;
  final int? mesFin;

  const PatoSkin({
    required this.id,
    required this.nombre,
    required this.frase,
    required this.rareza,
    this.universo = UniversoPato.especiales,
    required this.cuerpo,
    this.cuerpo2,
    this.pico = const Color(0xFFFF9F1C),
    this.efecto = EfectoCuerpo.ninguno,
    this.accesorio = Accesorio.ninguno,
    this.esTemporada = false,
    this.mesInicio,
    this.mesFin,
  });

  bool get brilla =>
      efecto == EfectoCuerpo.oro ||
      efecto == EfectoCuerpo.diamante ||
      efecto == EfectoCuerpo.jackpotEfecto;

  bool get estaActivoPorTemporada {
    if (!esTemporada) return true;
    final mesActual = DateTime.now().month;
    if (mesInicio != null && mesFin != null) {
      if (mesInicio! <= mesFin!) {
        return mesActual >= mesInicio! && mesActual <= mesFin!;
      } else {
        return mesActual >= mesInicio! || mesActual <= mesFin!;
      }
    }
    return true;
  }
}

String obtenerNombreEventoActivo() {
  final mes = DateTime.now().month;
  if (mes == 10 || mes == 11) {
    return '🏵️ ¡EVENTO DÍA DE MUERTOS ACTIVO! Skins exclusivas disponibles';
  } else if (mes == 12) {
    return '🎄 ¡EVENTO DE NAVIDAD ACTIVO! 4 Skins navideñas disponibles';
  }
  return '🎰 ¡LOTERÍA TESE ACTIVA! Busca el Pato Jackpot Cósmico (0.01%)';
}

const List<PatoSkin> catalogoPatos = [
  // 0..14 Base compatible
  PatoSkin(
    id: 'clasico',
    nombre: 'Patito Clásico',
    frase: 'El de toda la vida. Redondito, tierno y nunca falla en el receso.',
    rareza: Rareza.comun,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFFFD84D),
  ),
  PatoSkin(
    id: 'estudiante',
    nombre: 'Patito Estudiante TESE',
    frase: 'Se graduó con honores... pero de pedir tortas sin fila.',
    rareza: Rareza.comun,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFFFFD84D),
    accesorio: Accesorio.birrete,
  ),
  PatoSkin(
    id: 'matcha',
    nombre: 'Patito Matcha Latte',
    frase: 'Fresco, estético, zen y sin prisa para entrar al laboratorio.',
    rareza: Rareza.comun,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFB7E08C),
    cuerpo2: Color(0xFF86EFAC),
  ),
  PatoSkin(
    id: 'chicle',
    nombre: 'Patito Frappe Rosa',
    frase: 'Dulce, esponjoso y siempre pide postre después de comer.',
    rareza: Rareza.comun,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFFFB3D1),
    cuerpo2: Color(0xFFF472B6),
  ),
  PatoSkin(
    id: 'chef',
    nombre: 'Master Chef Patito',
    frase: 'Sus chilaquiles del kiosko tienen estrella Michelin.',
    rareza: Rareza.rara,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFFFFF3D6),
    accesorio: Accesorio.gorroChef,
  ),
  PatoSkin(
    id: 'hielo',
    nombre: 'Patito Lo-Fi Beats',
    frase: 'Su playlist relaja hasta en semana de proyectos finales.',
    rareza: Rareza.rara,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFA8DCFF),
    cuerpo2: Color(0xFF60A5FA),
    accesorio: Accesorio.auriculares,
  ),
  PatoSkin(
    id: 'cool',
    nombre: 'Patito Fachero',
    frase: 'Trae lentes oscuros hasta cuando está nublado en Ecatepec.',
    rareza: Rareza.rara,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFFFA94D),
    accesorio: Accesorio.lentes,
  ),
  PatoSkin(
    id: 'ninja',
    nombre: 'Patito Shinobi',
    frase: 'Usa el jutsu de clonación para no hacer fila en la cafetería.',
    rareza: Rareza.rara,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFF3A3A48),
    accesorio: Accesorio.ninja,
  ),
  PatoSkin(
    id: 'pirata',
    nombre: 'Capitán Barba Pato',
    frase: 'Navega los siete mares buscando la última mesa con sombra.',
    rareza: Rareza.epica,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFE76F51),
    accesorio: Accesorio.pirata,
  ),
  PatoSkin(
    id: 'mago',
    nombre: 'Patito Hechicero Supremo',
    frase: 'Hace aparecer sincronizadas y pasar Cálculo con 10.',
    rareza: Rareza.epica,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFF9B7BFF),
    cuerpo2: Color(0xFF6D28D9),
    accesorio: Accesorio.mago,
  ),
  PatoSkin(
    id: 'astronauta',
    nombre: 'Pato Ing. Aeronáutico',
    frase: 'Orgullo de Aeronáutica del TESE rumbo a la estratósfera.',
    rareza: Rareza.epica,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFFF1F5F9),
    cuerpo2: Color(0xFF94A3B8),
    accesorio: Accesorio.casco,
  ),
  PatoSkin(
    id: 'galaxia',
    nombre: 'Pato Cósmico Nebulosa',
    frase: 'Forjado del polvo de estrellas a la hora del almuerzo.',
    rareza: Rareza.mitica,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFF2D1B69),
    cuerpo2: Color(0xFF7B4DE0),
    pico: Color(0xFFFFC857),
    efecto: EfectoCuerpo.galaxia,
  ),
  PatoSkin(
    id: 'arcoiris',
    nombre: 'Pato Chroma RGB',
    frase: 'Corre a 240Hz con iluminación dinámica en cada pluma.',
    rareza: Rareza.mitica,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFF6BC5FF),
    efecto: EfectoCuerpo.arcoiris,
    accesorio: Accesorio.lentes,
  ),
  PatoSkin(
    id: 'oro',
    nombre: 'Emperador Pato Dorado',
    frase: 'Leyenda de 24 quilates del TESE. Da buena suerte en los exámenes.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFFFD54A),
    cuerpo2: Color(0xFFE09A00),
    pico: Color(0xFFFF7A00),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.corona,
  ),
  PatoSkin(
    id: 'diamante',
    nombre: 'Pato Diamante Celestial',
    frase: 'Brilla tanto que ilumina todo el edificio de Sistemas.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFBDF3FF),
    cuerpo2: Color(0xFFFFC2F0),
    efecto: EfectoCuerpo.diamante,
    accesorio: Accesorio.casco,
  ),
  // Nuevos Especiales
  PatoSkin(
    id: 'pato_ajolote',
    nombre: 'Patito Ajolote Rosa',
    frase: 'Orgullo de Xochimilco: tierno, regenera su hambre en 5 minutos.',
    rareza: Rareza.mitica,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFFFC2D9),
    cuerpo2: Color(0xFFFF85B3),
    pico: Color(0xFFFF5C93),
    efecto: EfectoCuerpo.diamante,
    accesorio: Accesorio.ajolote,
  ),
  PatoSkin(
    id: 'pato_capibara',
    nombre: 'Patito Capibara Zen',
    frase: 'Con una mandarina en la cabeza y cero estrés por los exámenes.',
    rareza: Rareza.rara,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFFC68B59),
    cuerpo2: Color(0xFF9C6644),
    pico: Color(0xFF7F4F24),
    accesorio: Accesorio.capibara,
  ),

  // ── LEYENDAS, ANIME & STREAMERS ──
  PatoSkin(
    id: 'insulini',
    nombre: 'Pato Insulini Piloto',
    frase:
        '¡Del TESE para el mundo! Con casco de aviador, goggles y cero miedo.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFFFFDF6B),
    cuerpo2: Color(0xFFF4A261),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.pilotoInsulini,
  ),
  PatoSkin(
    id: 'rockstar_rosa',
    nombre: 'Bocchi-Pato Guitarrista',
    frase:
        'Le da ansiedad hacer fila, por eso pide desde la app mientras toca un solo épico.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFFFF9EBB),
    cuerpo2: Color(0xFFFF6B9D),
    efecto: EfectoCuerpo.diamante,
    accesorio: Accesorio.bocchiRock,
  ),
  PatoSkin(
    id: 'gojo_pato',
    nombre: 'Pato Hechicero Infinito',
    frase: 'Expansión de Dominio: ¡Cafetería sin Filas Infinita! 🤞✨',
    rareza: Rareza.mitica,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFF1E1B4B),
    cuerpo2: Color(0xFF312E81),
    pico: Color(0xFF38BDF8),
    efecto: EfectoCuerpo.galaxia,
    accesorio: Accesorio.gojoAnime,
  ),
  PatoSkin(
    id: 'saiyajin_pato',
    nombre: 'Pato Súper Saiyajin',
    frase:
        '¡Su nivel de hambre supera los 9,000 después de 4 horas de laboratorio!',
    rareza: Rareza.mitica,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFFF97316),
    cuerpo2: Color(0xFF1D4ED8),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.saiyajin,
  ),
  PatoSkin(
    id: 'streamer_pato',
    nombre: 'Pato Streamer Pro',
    frase: 'Prende stream en Twitch mientras espera el ¡CUAC! de su pedido.',
    rareza: Rareza.epica,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFF8B5CF6),
    cuerpo2: Color(0xFFEC4899),
    accesorio: Accesorio.streamerRgb,
  ),
  // Nuevos Anime & Leyendas
  PatoSkin(
    id: 'pato_cazador',
    nombre: 'Pato Cazador de Demonios',
    frase: 'Respiración del Hambre, Primera Postura: ¡Torta con Aguacate!',
    rareza: Rareza.epica,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFF10B981),
    cuerpo2: Color(0xFF111827),
    pico: Color(0xFFFBBF24),
    accesorio: Accesorio.cazadorDemonios,
  ),
  PatoSkin(
    id: 'pato_sombrero_paja',
    nombre: 'Pato Rey de los Piratas',
    frase: '¡Voy a ser el Rey de los Chilaquiles del TESE!',
    rareza: Rareza.legendaria,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFFEF4444),
    cuerpo2: Color(0xFF2563EB),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.sombreroPaja,
  ),
  PatoSkin(
    id: 'pato_deseo_estrella',
    nombre: 'Pato Deseo 5 Estrellas',
    frase: '¡Cayó del cielo en luz dorada! Trae suerte legendaria al receso.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.leyendas,
    cuerpo: Color(0xFFFFF3B0),
    cuerpo2: Color(0xFFFFB703),
    pico: Color(0xFFFF7A00),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.estrellaDeseo,
  ),

  // ── UNIVERSO HÉROES & CÓMICS ──
  PatoSkin(
    id: 'spider_pato',
    nombre: 'Spidey-Pato',
    frase: 'Tu vecino amigable del TESE. Atrapa su torta con telaraña.',
    rareza: Rareza.mitica,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFFE62429),
    cuerpo2: Color(0xFF1D4ED8),
    pico: Color(0xFFFFB703),
    accesorio: Accesorio.spiderman,
  ),
  PatoSkin(
    id: 'iron_pato',
    nombre: 'Iron-Pato Mark LXXXV',
    frase: 'Genio, millonario y con Reactor Arc para calentar sus chilaquiles.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFFB91C1C),
    cuerpo2: Color(0xFFF59E0B),
    pico: Color(0xFFFBBF24),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.ironman,
  ),
  PatoSkin(
    id: 'venom_pato',
    nombre: 'Venom-Pato Simbionte',
    frase: '¡NOSOTROS TENEMOS HAMBRE! Y queremos unos tacos con todo.',
    rareza: Rareza.mitica,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFF18181B),
    cuerpo2: Color(0xFF3F3F46),
    pico: Color(0xFFF43F5E),
    accesorio: Accesorio.venom,
  ),
  PatoSkin(
    id: 'bati_pato',
    nombre: 'Bati-Pato Nocturno',
    frase:
        'Vigila el Kiosko de Sistemas desde las sombras. ¡Yo soy la venganza!',
    rareza: Rareza.epica,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFF1F2937),
    cuerpo2: Color(0xFF111827),
    pico: Color(0xFFFACC15),
    accesorio: Accesorio.batman,
  ),
  PatoSkin(
    id: 'wolverine_pato',
    nombre: 'Pato Wolverine X',
    frase: 'Garras de Adamantium listas para partir la milanesa, bub.',
    rareza: Rareza.epica,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFFFACC15),
    cuerpo2: Color(0xFF1E3A8A),
    accesorio: Accesorio.wolverine,
  ),
  PatoSkin(
    id: 'dead_pato',
    nombre: 'Dead-Pato Mercenario',
    frase:
        'Rompe la cuarta pared mientras pide unas chimichangas en la cafetería.',
    rareza: Rareza.epica,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFFDC2626),
    cuerpo2: Color(0xFF18181B),
    accesorio: Accesorio.deadpool,
  ),
  PatoSkin(
    id: 'hulk_pato',
    nombre: 'Hulk-Pato Radiactivo',
    frase: '¡PATO APLASTA EL HAMBRE! Siempre pide doble porción de arroz.',
    rareza: Rareza.rara,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFF4ADE80),
    cuerpo2: Color(0xFF7E22CE),
    accesorio: Accesorio.ninja,
  ),
  // Nuevo Marvel
  PatoSkin(
    id: 'capitan_pato',
    nombre: 'Capi-Pato Escudo',
    frase: '¡Patitos, reúnanse! Defiende el último lugar libre de la mesa.',
    rareza: Rareza.epica,
    universo: UniversoPato.marvel,
    cuerpo: Color(0xFF2563EB),
    cuerpo2: Color(0xFF1E3A8A),
    pico: Color(0xFFEF4444),
    accesorio: Accesorio.capitanEscudo,
  ),

  // ── CARRERAS DEL TESE ──
  PatoSkin(
    id: 'ing_sistemas',
    nombre: 'Pato Ing. en Computación',
    frase:
        'Su código compila a la primera gracias a una torta y un café bien cargado.',
    rareza: Rareza.epica,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFF1E293B),
    cuerpo2: Color(0xFF0F172A),
    pico: Color(0xFF00F5D4),
    accesorio: Accesorio.visorSistemas,
  ),
  PatoSkin(
    id: 'ing_mecatronica',
    nombre: 'Pato Ing. Mecatrónico',
    frase: 'Mitad patito, mitad ESP32-S3 con sensores láser de proximidad.',
    rareza: Rareza.epica,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFF94A3B8),
    cuerpo2: Color(0xFF475569),
    pico: Color(0xFFFF6B35),
    accesorio: Accesorio.visorMeca,
  ),
  PatoSkin(
    id: 'ing_industrial',
    nombre: 'Pato Ing. Industrial',
    frase: 'Optimiza las filas del receso con Six Sigma y casco de seguridad.',
    rareza: Rareza.rara,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFF60A5FA),
    cuerpo2: Color(0xFF2563EB),
    accesorio: Accesorio.cascoIng,
  ),
  PatoSkin(
    id: 'ing_quimica',
    nombre: 'Pato Ing. Químico / Bioquímico',
    frase: 'Sintetizó en el laboratorio la fórmula de la salsa verde perfecta.',
    rareza: Rareza.rara,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFFA7F3D0),
    cuerpo2: Color(0xFF10B981),
    accesorio: Accesorio.lentesQuimica,
  ),
  PatoSkin(
    id: 'conta_gestion',
    nombre: 'Pato Ejecutivo / Gestión',
    frase: 'Administra sus puntos del Gachapón con mentalidad de tiburón.',
    rareza: Rareza.comun,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFFFDE047),
    cuerpo2: Color(0xFFEAB308),
    accesorio: Accesorio.lentes,
  ),
  // Nuevos TESE
  PatoSkin(
    id: 'ing_electronica',
    nombre: 'Pato Ing. Electrónico',
    frase: 'Nunca quema un LED y su protoboard siempre está impecable.',
    rareza: Rareza.rara,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFF38BDF8),
    cuerpo2: Color(0xFF0369A1),
    pico: Color(0xFFFACC15),
    accesorio: Accesorio.electronica,
  ),
  PatoSkin(
    id: 'pato_taquero',
    nombre: 'Pato Taquero Programador',
    frase:
        'En la mañana hace apps en Flutter y en la tarde sirve tacos de pastor.',
    rareza: Rareza.epica,
    universo: UniversoPato.tese,
    cuerpo: Color(0xFFFFE5B4),
    cuerpo2: Color(0xFFF59E0B),
    accesorio: Accesorio.taquero,
  ),

  // ── 🏵️🎄 EXCLUSIVOS DE TEMPORADA (DÍA DE MUERTOS: OCT-NOV | NAVIDAD: DIC) ──
  PatoSkin(
    id: 'pato_catrina',
    nombre: 'Pato Catrina de Ofrenda',
    frase:
        'Exclusivo Día de Muertos: Llega entre pétalos de cempasúchil por su pan de muerto.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.temporal,
    cuerpo: Color(0xFFF8FAFC),
    cuerpo2: Color(0xFFE2E8F0),
    pico: Color(0xFFFF7A00),
    efecto: EfectoCuerpo.oro,
    accesorio: Accesorio.catrinaMuertos,
    esTemporada: true,
    mesInicio: 10,
    mesFin: 11,
  ),
  PatoSkin(
    id: 'pato_pan_muerto',
    nombre: 'Patito Cempasúchil',
    frase:
        'Exclusivo Día de Muertos: Espolvoreado con azúcar rosita y aroma a tradición.',
    rareza: Rareza.mitica,
    universo: UniversoPato.temporal,
    cuerpo: Color(0xFFFF9F1C),
    cuerpo2: Color(0xFFD97706),
    pico: Color(0xFFEC4899),
    accesorio: Accesorio.panDeMuerto,
    esTemporada: true,
    mesInicio: 10,
    mesFin: 11,
  ),
  PatoSkin(
    id: 'pato_santa',
    nombre: 'Santa Patito Navideño',
    frase:
        'Exclusivo de Diciembre: Reparte tortas y ponche caliente en su trineo.',
    rareza: Rareza.legendaria,
    universo: UniversoPato.temporal,
    cuerpo: Color(0xFFEF4444),
    cuerpo2: Color(0xFFB91C1C),
    efecto: EfectoCuerpo.diamante,
    accesorio: Accesorio.santaNavidad,
    esTemporada: true,
    mesInicio: 12,
    mesFin: 12,
  ),
  PatoSkin(
    id: 'pato_reno',
    nombre: 'Patito Rodolfo el Reno',
    frase:
        'Exclusivo de Diciembre: Su piquito brilla en la neblina matutina del TESE.',
    rareza: Rareza.mitica,
    universo: UniversoPato.temporal,
    cuerpo: Color(0xFF92400E),
    cuerpo2: Color(0xFF78350F),
    pico: Color(0xFFEF4444),
    accesorio: Accesorio.renoNavidad,
    esTemporada: true,
    mesInicio: 12,
    mesFin: 12,
  ),
  // Nuevos Navidad Diciembre
  PatoSkin(
    id: 'pato_muneco_nieve',
    nombre: 'Patito Muñeco de Nieve',
    frase:
        'Exclusivo de Diciembre: Bien abrigado con su bufanda para el frío de las 7 AM.',
    rareza: Rareza.epica,
    universo: UniversoPato.temporal,
    cuerpo: Color(0xFFF8FAFC),
    cuerpo2: Color(0xFFBAE6FD),
    pico: Color(0xFFFF7A00),
    efecto: EfectoCuerpo.diamante,
    accesorio: Accesorio.munecoNieve,
    esTemporada: true,
    mesInicio: 12,
    mesFin: 12,
  ),
  PatoSkin(
    id: 'pato_jengibre',
    nombre: 'Patito Galleta Jengibre',
    frase:
        'Exclusivo de Diciembre: Recién horneado con glaseado dulce y espíritu navideño.',
    rareza: Rareza.rara,
    universo: UniversoPato.temporal,
    cuerpo: Color(0xFFC2783B),
    cuerpo2: Color(0xFF9A5524),
    pico: Color(0xFFEF4444),
    accesorio: Accesorio.galletaJengibre,
    esTemporada: true,
    mesInicio: 12,
    mesFin: 12,
  ),

  // ── 🎰 EL JACKPOT SUPREMO (0.01% LOTERÍA TESE) ──
  PatoSkin(
    id: 'pato_jackpot_supremo',
    nombre: 'Pato Jackpot Lotería TESE',
    frase: '🎰 ¡PREMIO MAYOR (0.01%)! Eres una leyenda viviente del campus.',
    rareza: Rareza.jackpot,
    universo: UniversoPato.especiales,
    cuerpo: Color(0xFF00F5D4),
    cuerpo2: Color(0xFFFF007F),
    pico: Color(0xFFFFD700),
    efecto: EfectoCuerpo.jackpotEfecto,
    accesorio: Accesorio.corona,
  ),
];

Color ajustarLuzPato(Color c, double delta) {
  final hsl = HSLColor.fromColor(c);
  final luz = math.max(0.0, math.min(1.0, hsl.lightness + delta));
  return hsl.withLightness(luz).toColor();
}

// ═════════════════════ EL PATITO HD KAWAII CON ANIMACIÓN VIVA ═════════════════════

class PatoVista extends StatelessWidget {
  final PatoSkin skin;
  final Animation<double>? reloj;
  final double tamano;

  const PatoVista({
    super.key,
    required this.skin,
    this.reloj,
    this.tamano = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: tamano,
        height: tamano,
        child: AspectRatio(
          aspectRatio: 1.0,
          child: CustomPaint(
            painter: _PintorPato(skin, reloj ?? kAlwaysCompleteAnimation),
          ),
        ),
      ),
    );
  }
}

class _PintorPato extends CustomPainter {
  final PatoSkin skin;
  final Animation<double> reloj;
  _PintorPato(this.skin, this.reloj) : super(repaint: reloj);

  static const List<Offset> _estrellas = [
    Offset(58, 58),
    Offset(140, 46),
    Offset(88, 118),
    Offset(150, 132),
    Offset(52, 150),
    Offset(118, 168),
    Offset(104, 66),
    Offset(30, 110),
  ];

  static const List<Offset> _brillitos = [
    Offset(22, 40),
    Offset(180, 52),
    Offset(16, 136),
    Offset(186, 146),
    Offset(100, 8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = reloj.value;
    final bool animado = reloj != kAlwaysCompleteAnimation;

    final double ondaResp = animado ? math.sin(t * 2 * math.pi) : 0.0;
    final double ondaAla = animado ? math.sin(t * 4 * math.pi) * 0.18 : 0.0;
    final double inclinacion =
        animado ? math.sin(t * 2 * math.pi) * 0.038 : 0.0;
    final double rebotePata = animado ? math.sin(t * 4 * math.pi) * 1.4 : 0.0;
    final bool parpadeando = animado && (t > 0.89 && t < 0.96);

    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);
    const area = Rect.fromLTWH(0, 0, 200, 200);

    // Aura celestial giratoria para Mítica, Legendaria y Jackpot
    if (skin.rareza.index >= Rareza.mitica.index) {
      _dibujarAuraRareza(canvas, t);
    }

    // Sombra suave con halo de rareza
    final colorRareza = skin.rareza.color;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(100, 191),
        width: 132 - ondaResp * 7,
        height: 17,
      ),
      Paint()..color = colorRareza.withValues(alpha: 0.30),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(100, 191),
        width: 110 - ondaResp * 5,
        height: 11,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    // Patitas con leve rebote alternado
    final pataPaint = Paint()..color = skin.pico;
    final pataBorde =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = ajustarLuzPato(skin.pico, -0.22);
    final rectPataIzq = Rect.fromCenter(
      center: Offset(73, 186 - rebotePata.clamp(0, 2)),
      width: 34,
      height: 16,
    );
    final rectPataDer = Rect.fromCenter(
      center: Offset(127, 186 - (-rebotePata).clamp(0, 2)),
      width: 34,
      height: 16,
    );
    for (final rp in [rectPataIzq, rectPataDer]) {
      canvas.drawOval(rp, pataPaint);
      canvas.drawOval(
        Rect.fromCenter(
          center: rp.center.translate(0, -2.5),
          width: 18,
          height: 5,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.30),
      );
      canvas.drawOval(rp, pataBorde);
    }

    // Bloque animado principal (respiración + ligera inclinación kawaii)
    canvas.save();
    canvas.translate(100, 150 - ondaResp * 3.2);
    canvas.rotate(inclinacion);
    canvas.translate(-100, -150);

    final relleno = _relleno(area, t);
    final contorno =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeJoin = StrokeJoin.round
          ..color = ajustarLuzPato(skin.cuerpo, -0.28);
    final alaPintura = Paint()..color = ajustarLuzPato(skin.cuerpo, -0.04);

    canvas.saveLayer(area, Paint());

    // Cuerpo pachoncito con squash & stretch sutil
    final cuerpo = Rect.fromCenter(
      center: const Offset(100, 141),
      width: 146 + ondaResp * 3,
      height: 100 - ondaResp * 2,
    );
    canvas.drawOval(cuerpo, relleno);

    // Pancita iluminada suave
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 148), width: 96, height: 68),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.34),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCenter(
            center: const Offset(100, 148),
            width: 96,
            height: 68,
          ),
        ),
    );
    canvas.drawOval(cuerpo, contorno);

    // Alitas con movimiento juguetón
    _ala(canvas, const Offset(37, 141), -0.42 + ondaAla, alaPintura, contorno);
    _ala(canvas, const Offset(163, 141), 0.42 - ondaAla, alaPintura, contorno);

    // Sombra suave bajo la barbilla para dar volumen 3D
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 127), width: 76, height: 22),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    // Cabecita kawaii ligeramente más ancha y esponjosa
    final cabeza = Rect.fromCenter(
      center: const Offset(100, 82),
      width: 128,
      height: 120,
    );
    canvas.drawOval(cabeza, relleno);

    // Brillo superior de peluche (rim highlight)
    canvas.save();
    canvas.translate(72, 46);
    canvas.rotate(-0.42);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 38, height: 17),
      Paint()..color = Colors.white.withValues(alpha: 0.36),
    );
    canvas.restore();

    canvas.drawOval(cabeza, contorno);

    // Mechoncito esponjoso en la coronilla
    final mechon =
        Path()
          ..moveTo(92, 23)
          ..quadraticBezierTo(84, 3, 106, 4)
          ..quadraticBezierTo(101, 13, 108, 22)
          ..quadraticBezierTo(118, 7, 124, 15)
          ..quadraticBezierTo(115, 22, 106, 26)
          ..close();
    canvas.drawPath(mechon, relleno);
    canvas.drawPath(mechon, contorno);

    if (skin.efecto == EfectoCuerpo.galaxia ||
        skin.efecto == EfectoCuerpo.jackpotEfecto) {
      _estrellasCuerpo(canvas, t);
    }
    if (skin.brilla) _brilloBarrido(canvas, t);
    canvas.restore();

    _cara(canvas, parpadeando, t);
    _accesorio(canvas, t);

    canvas.restore();

    if (skin.rareza.index >= Rareza.mitica.index) {
      _destellos(canvas, t);
    }
    canvas.restore();
  }

  void _dibujarAuraRareza(Canvas canvas, double t) {
    final c = skin.rareza.color;
    final pulso = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
    final centro = const Offset(100, 106);

    canvas.drawCircle(
      centro,
      78 + pulso * 6,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c.withValues(alpha: 0.28 + pulso * 0.12),
            c.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: centro, radius: 86)),
    );

    if (skin.rareza == Rareza.legendaria || skin.rareza == Rareza.jackpot) {
      canvas.save();
      canvas.translate(centro.dx, centro.dy);
      canvas.rotate(t * 2 * math.pi);
      final aroPaint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color = c.withValues(alpha: 0.45);
      for (int i = 0; i < 6; i++) {
        final ang = i * (math.pi / 3);
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: 84),
          ang,
          0.42,
          false,
          aroPaint,
        );
      }
      canvas.restore();
    }
  }

  Paint _relleno(Rect area, double t) {
    final p = Paint();
    if (skin.efecto == EfectoCuerpo.arcoiris ||
        skin.efecto == EfectoCuerpo.jackpotEfecto) {
      p.shader = SweepGradient(
        colors: const [
          Color(0xFFFF007F),
          Color(0xFFFFD700),
          Color(0xFF00F5D4),
          Color(0xFF38B6FF),
          Color(0xFFB56BFF),
          Color(0xFFFF007F),
        ],
        transform: GradientRotation(t * 2 * math.pi),
      ).createShader(area);
    } else if (skin.cuerpo2 != null) {
      p.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [ajustarLuzPato(skin.cuerpo, 0.10), skin.cuerpo, skin.cuerpo2!],
      ).createShader(area);
    } else {
      p.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          ajustarLuzPato(skin.cuerpo, 0.14),
          skin.cuerpo,
          ajustarLuzPato(skin.cuerpo, -0.10),
        ],
      ).createShader(area);
    }
    return p;
  }

  void _ala(
    Canvas canvas,
    Offset centro,
    double giro,
    Paint relleno,
    Paint contorno,
  ) {
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(giro);
    final r = Rect.fromCenter(center: Offset.zero, width: 32, height: 58);
    canvas.drawOval(r, relleno);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -10), width: 16, height: 22),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    canvas.drawOval(r, contorno);
    canvas.restore();
  }

  void _brilloBarrido(Canvas canvas, double t) {
    final x = -70 + 340 * t;
    final banda =
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + 38, 0)
          ..lineTo(x - 22, 200)
          ..lineTo(x - 60, 200)
          ..close();
    canvas.drawPath(
      banda,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..blendMode = BlendMode.srcATop,
    );
  }

  void _estrellasCuerpo(Canvas canvas, double t) {
    for (var i = 0; i < _estrellas.length; i++) {
      final brillo =
          0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * 2 * math.pi + i * 1.7));
      canvas.drawCircle(
        _estrellas[i],
        1.8 + (i % 3) * 0.7,
        Paint()
          ..color = Colors.white.withValues(alpha: brillo)
          ..blendMode = BlendMode.srcATop,
      );
    }
  }

  void _destellos(Canvas canvas, double t) {
    for (var i = 0; i < _brillitos.length; i++) {
      final fase = 0.5 + 0.5 * math.sin(t * 2 * math.pi + i * 1.3);
      final r = 5 + 9 * fase;
      final c = _brillitos[i];
      final estrella =
          Path()
            ..moveTo(c.dx, c.dy - r)
            ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
            ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
            ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
            ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
            ..close();
      canvas.drawPath(
        estrella,
        Paint()
          ..color = (i.isEven ? Colors.white : skin.rareza.color).withValues(
            alpha: 0.35 + 0.65 * fase,
          ),
      );
    }
  }

  void _cara(Canvas canvas, bool parpadeando, double t) {
    // Mejillas rosadas estilo kawaii con rayitas sutiles
    final rubor =
        Paint()..color = const Color(0xFFFF7597).withValues(alpha: 0.52);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(54, 99), width: 24, height: 14),
      rubor,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(146, 99), width: 24, height: 14),
      rubor,
    );
    final rayitaRubor =
        Paint()
          ..color = const Color(0xFFFF4D8D).withValues(alpha: 0.45)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
    for (final bx in const [49.0, 55.0, 141.0, 147.0]) {
      canvas.drawLine(Offset(bx, 102), Offset(bx + 3, 96), rayitaRubor);
    }

    // Ojos grandes y expresivos
    final ojoNegro = Paint()..color = const Color(0xFF14141F);
    final luzBlanca = Paint()..color = Colors.white;
    final brilloDorado =
        Paint()
          ..color = const Color(
            0xFFFFE57F,
          ).withValues(alpha: 0.7 + 0.3 * math.sin(t * 4 * math.pi));

    for (final c in const [Offset(73, 80), Offset(127, 80)]) {
      if (parpadeando || skin.accesorio == Accesorio.capibara) {
        final arcoOjo =
            Paint()
              ..color = const Color(0xFF14141F)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.6
              ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(center: c.translate(0, 2), width: 17, height: 11),
          math.pi,
          math.pi,
          false,
          arcoOjo,
        );
      } else {
        canvas.drawCircle(c, 9.5, ojoNegro);
        // Reflejo inferior suave de iris
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: 7.2),
          0.35,
          2.4,
          false,
          Paint()
            ..color = skin.rareza.color.withValues(alpha: 0.38)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
        // Brillos anime
        canvas.drawCircle(c.translate(-2.8, -3.0), 3.6, luzBlanca);
        canvas.drawCircle(c.translate(2.8, 2.8), 1.7, luzBlanca);
        if (skin.rareza.index >= Rareza.legendaria.index) {
          canvas.drawCircle(c.translate(-1.0, 3.6), 1.4, brilloDorado);
        }
      }
    }

    // Pico 3D con sonrisa sutil
    final picoInf = Rect.fromCenter(
      center: const Offset(100, 105),
      width: 34,
      height: 17,
    );
    canvas.drawOval(picoInf, Paint()..color = ajustarLuzPato(skin.pico, -0.14));

    final picoSup = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(100, 98), width: 48, height: 22),
      const Radius.circular(12),
    );
    canvas.drawRRect(picoSup, Paint()..color = skin.pico);
    canvas.drawRRect(
      picoSup,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = ajustarLuzPato(skin.pico, -0.22),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(94, 92), width: 18, height: 5),
      Paint()..color = Colors.white.withValues(alpha: 0.50),
    );
  }

  void _accesorio(Canvas canvas, double t) {
    switch (skin.accesorio) {
      case Accesorio.ninguno:
        break;
      case Accesorio.birrete:
        _birrete(canvas);
      case Accesorio.gorroChef:
        _gorroChef(canvas);
      case Accesorio.lentes:
        _lentes(canvas);
      case Accesorio.corona:
        _corona(canvas);
      case Accesorio.casco:
        _casco(canvas);
      case Accesorio.mago:
        _mago(canvas);
      case Accesorio.auriculares:
        _auriculares(canvas);
      case Accesorio.ninja:
        _ninja(canvas);
      case Accesorio.pirata:
        _pirata(canvas);
      case Accesorio.pilotoInsulini:
        _pilotoInsulini(canvas);
      case Accesorio.spiderman:
        _spiderman(canvas);
      case Accesorio.ironman:
        _ironman(canvas);
      case Accesorio.wolverine:
        _wolverine(canvas);
      case Accesorio.deadpool:
        _deadpool(canvas);
      case Accesorio.cascoIng:
        _cascoIng(canvas);
      case Accesorio.visorSistemas:
        _visorSistemas(canvas);
      case Accesorio.visorMeca:
        _visorMeca(canvas);
      case Accesorio.lentesQuimica:
        _lentesQuimica(canvas);
      case Accesorio.bocchiRock:
        _bocchiRock(canvas);
      case Accesorio.gojoAnime:
        _gojoAnime(canvas);
      case Accesorio.saiyajin:
        _saiyajin(canvas);
      case Accesorio.venom:
        _venom(canvas);
      case Accesorio.batman:
        _batman(canvas);
      case Accesorio.streamerRgb:
        _streamerRgb(canvas, t);
      case Accesorio.catrinaMuertos:
        _catrinaMuertos(canvas);
      case Accesorio.panDeMuerto:
        _panDeMuerto(canvas);
      case Accesorio.renoNavidad:
        _renoNavidad(canvas);
      case Accesorio.santaNavidad:
        _santaNavidad(canvas);
      case Accesorio.ajolote:
        _ajolote(canvas);
      case Accesorio.capibara:
        _capibara(canvas);
      case Accesorio.taquero:
        _taquero(canvas);
      case Accesorio.electronica:
        _electronica(canvas, t);
      case Accesorio.cazadorDemonios:
        _cazadorDemonios(canvas);
      case Accesorio.sombreroPaja:
        _sombreroPaja(canvas);
      case Accesorio.capitanEscudo:
        _capitanEscudo(canvas);
      case Accesorio.munecoNieve:
        _munecoNieve(canvas);
      case Accesorio.galletaJengibre:
        _galletaJengibre(canvas);
      case Accesorio.estrellaDeseo:
        _estrellaDeseo(canvas, t);
    }
  }

  void _birrete(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(68, 36, 132, 58),
        const Radius.circular(8),
      ),
      Paint()..color = colorVerdeTese,
    );
    final tablero =
        Path()
          ..moveTo(100, 12)
          ..lineTo(164, 32)
          ..lineTo(100, 52)
          ..lineTo(36, 32)
          ..close();
    canvas.drawPath(tablero, Paint()..color = colorVerdeOscuro);
    final cordon =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = colorAmarilloTese;
    canvas.drawLine(const Offset(100, 32), const Offset(150, 38), cordon);
    canvas.drawLine(const Offset(150, 38), const Offset(150, 58), cordon);
    canvas.drawCircle(
      const Offset(100, 32),
      4,
      Paint()..color = colorAmarilloTese,
    );
  }

  void _gorroChef(Canvas canvas) {
    const centros = [Offset(72, 28), Offset(128, 28), Offset(100, 16)];
    const radios = [19.0, 19.0, 24.0];
    final banda = RRect.fromRectAndRadius(
      const Rect.fromLTRB(66, 34, 134, 54),
      const Radius.circular(8),
    );
    final trazo =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xFFD5DBE0);
    final blanco = Paint()..color = Colors.white;
    for (var i = 0; i < centros.length; i++) {
      canvas.drawCircle(centros[i], radios[i], trazo);
    }
    canvas.drawRRect(banda, trazo);
    for (var i = 0; i < centros.length; i++) {
      canvas.drawCircle(centros[i], radios[i], blanco);
    }
    canvas.drawRRect(banda, blanco);
  }

  void _lentes(Canvas canvas) {
    const negro = Color(0xFF14181B);
    final izq = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(74, 80), width: 40, height: 28),
      const Radius.circular(9),
    );
    final der = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(126, 80), width: 40, height: 28),
      const Radius.circular(9),
    );
    final armazon =
        Paint()
          ..color = negro
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(94, 78), const Offset(106, 78), armazon);
    canvas.drawLine(const Offset(54, 78), const Offset(38, 74), armazon);
    canvas.drawLine(const Offset(146, 78), const Offset(162, 74), armazon);
    canvas.drawRRect(izq, Paint()..color = negro);
    canvas.drawRRect(der, Paint()..color = negro);
    final brillo =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(62, 73), const Offset(70, 85), brillo);
    canvas.drawLine(const Offset(114, 73), const Offset(122, 85), brillo);
  }

  void _corona(Canvas canvas) {
    final dorado =
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE27A), Color(0xFFE5A800)],
          ).createShader(const Rect.fromLTWH(58, 4, 84, 46));
    final corona =
        Path()
          ..moveTo(60, 46)
          ..lineTo(56, 12)
          ..lineTo(80, 30)
          ..lineTo(100, 4)
          ..lineTo(120, 30)
          ..lineTo(144, 12)
          ..lineTo(140, 46)
          ..close();
    canvas.drawPath(corona, dorado);
    canvas.drawPath(
      corona,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFFB45309),
    );
    canvas.drawCircle(
      const Offset(100, 32),
      5.5,
      Paint()..color = const Color(0xFFFF4D6D),
    );
  }

  void _casco(Canvas canvas) {
    const c = Offset(100, 80);
    canvas.drawCircle(
      c,
      68,
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      c,
      68,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Colors.white.withValues(alpha: 0.8),
    );
    final collar = RRect.fromRectAndRadius(
      const Rect.fromLTRB(36, 128, 164, 150),
      const Radius.circular(10),
    );
    canvas.drawRRect(collar, Paint()..color = const Color(0xFFC9D3DB));
  }

  void _mago(Canvas canvas) {
    final cono =
        Path()
          ..moveTo(56, 46)
          ..quadraticBezierTo(84, 22, 104, 2)
          ..quadraticBezierTo(114, 22, 144, 46)
          ..close();
    canvas.drawPath(cono, Paint()..color = const Color(0xFF5B3FD0));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 46), width: 128, height: 20),
      Paint()..color = const Color(0xFF4B2FC0),
    );
    canvas.drawCircle(
      const Offset(100, 26),
      5,
      Paint()..color = colorAmarilloTese,
    );
  }

  void _auriculares(Canvas canvas) {
    final banda =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF2B2B35);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(100, 84), radius: 68),
      math.pi * 1.04,
      math.pi * 0.92,
      false,
      banda,
    );
    for (final x in const [32.0, 168.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 90), width: 20, height: 44),
          const Radius.circular(9),
        ),
        Paint()..color = colorAmarilloTese,
      );
    }
  }

  void _ninja(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(38, 48, 162, 66),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFD62828),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(100, 57), width: 38, height: 13),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFCFD8DC),
    );
  }

  void _pirata(Canvas canvas) {
    final negro = Paint()..color = const Color(0xFF1B1B22);
    final sombrero =
        Path()
          ..moveTo(26, 52)
          ..quadraticBezierTo(60, 26, 100, 4)
          ..quadraticBezierTo(140, 26, 174, 52)
          ..quadraticBezierTo(100, 40, 26, 52)
          ..close();
    canvas.drawPath(sombrero, negro);
    canvas.drawCircle(const Offset(74, 80), 12, negro);
  }

  void _pilotoInsulini(Canvas canvas) {
    final cuero = Paint()..color = const Color(0xFF6B3E26);
    final cueroOsc = Paint()..color = const Color(0xFF4A2816);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(100, 74), radius: 64),
      math.pi * 1.02,
      math.pi * 0.96,
      true,
      cuero,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(34, 58, 52, 108),
        const Radius.circular(10),
      ),
      cueroOsc,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(148, 58, 166, 108),
        const Radius.circular(10),
      ),
      cueroOsc,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(50, 38, 150, 56),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFF5EBE1),
    );
    for (final x in const [76.0, 124.0]) {
      canvas.drawCircle(
        Offset(x, 45),
        15,
        Paint()..color = const Color(0xFFD97706),
      );
      canvas.drawCircle(
        Offset(x, 45),
        11,
        Paint()..color = const Color(0xFF38BDF8),
      );
    }
  }

  void _spiderman(Canvas canvas) {
    final negro =
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round;
    final blanco = Paint()..color = Colors.white;
    final ojoIzq =
        Path()
          ..moveTo(50, 66)
          ..quadraticBezierTo(72, 58, 90, 82)
          ..quadraticBezierTo(66, 98, 50, 66)
          ..close();
    final ojoDer =
        Path()
          ..moveTo(150, 66)
          ..quadraticBezierTo(128, 58, 110, 82)
          ..quadraticBezierTo(134, 98, 150, 66)
          ..close();
    canvas.drawPath(ojoIzq, blanco);
    canvas.drawPath(ojoIzq, negro);
    canvas.drawPath(ojoDer, blanco);
    canvas.drawPath(ojoDer, negro);
  }

  void _ironman(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(58, 42, 142, 92),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFFFBBF24),
    );
    final luzAzul = Paint()..color = const Color(0xFF38BDF8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(64, 72, 89, 81),
        const Radius.circular(3),
      ),
      luzAzul,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(111, 72, 136, 81),
        const Radius.circular(3),
      ),
      luzAzul,
    );
    canvas.drawCircle(
      const Offset(100, 145),
      13,
      Paint()..color = const Color(0xFF0284C7),
    );
    canvas.drawCircle(const Offset(100, 145), 8, Paint()..color = Colors.white);
  }

  void _wolverine(Canvas canvas) {
    final negro = Paint()..color = const Color(0xFF111827);
    canvas.drawPath(
      Path()
        ..moveTo(68, 86)
        ..lineTo(26, 36)
        ..lineTo(54, 60)
        ..lineTo(86, 80)
        ..close(),
      negro,
    );
    canvas.drawPath(
      Path()
        ..moveTo(132, 86)
        ..lineTo(174, 36)
        ..lineTo(146, 60)
        ..lineTo(114, 80)
        ..close(),
      negro,
    );
  }

  void _deadpool(Canvas canvas) {
    final negro = Paint()..color = const Color(0xFF18181B);
    final blanco = Paint()..color = Colors.white;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(74, 78), width: 32, height: 42),
      negro,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(126, 78), width: 32, height: 42),
      negro,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(74, 78), width: 14, height: 10),
      blanco,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(126, 78), width: 14, height: 12),
      blanco,
    );
  }

  void _cascoIng(Canvas canvas) {
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(100, 56), radius: 52),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(40, 48, 160, 58),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFEAB308),
    );
  }

  void _visorSistemas(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(48, 66, 152, 92),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(52, 70, 148, 88),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF00F5D4).withValues(alpha: 0.88),
    );
    _auriculares(canvas);
  }

  void _visorMeca(Canvas canvas) {
    final metal = Paint()..color = const Color(0xFF64748B);
    canvas.drawRect(const Rect.fromLTRB(97, 4, 103, 26), metal);
    canvas.drawCircle(
      const Offset(100, 6),
      6.5,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(const Offset(126, 80), 17, metal);
    canvas.drawCircle(
      const Offset(126, 80),
      11,
      Paint()..color = const Color(0xFFEF4444),
    );
  }

  void _lentesQuimica(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTRB(52, 66, 148, 94),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF6EE7B7).withValues(alpha: 0.55),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFF059669)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  void _bocchiRock(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(134, 40, 154, 60),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(146, 54, 166, 74),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.save();
    canvas.translate(105, 148);
    canvas.rotate(-0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-55, -5, 15, 5),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(18, 0), width: 42, height: 32),
      Paint()..color = const Color(0xFF18181B),
    );
    canvas.restore();
  }

  void _gojoAnime(Canvas canvas) {
    final picos =
        Path()
          ..moveTo(46, 52)
          ..lineTo(34, 22)
          ..lineTo(66, 34)
          ..lineTo(78, 8)
          ..lineTo(100, 28)
          ..lineTo(122, 6)
          ..lineTo(134, 34)
          ..lineTo(166, 22)
          ..lineTo(154, 52)
          ..close();
    canvas.drawPath(picos, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(40, 62, 160, 88),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF0F172A),
    );
  }

  void _saiyajin(Canvas canvas) {
    final pelo =
        Path()
          ..moveTo(44, 56)
          ..lineTo(18, 28)
          ..lineTo(56, 34)
          ..lineTo(48, 6)
          ..lineTo(84, 26)
          ..lineTo(100, 0)
          ..lineTo(116, 26)
          ..lineTo(152, 6)
          ..lineTo(144, 34)
          ..lineTo(182, 28)
          ..lineTo(156, 56)
          ..close();
    canvas.drawPath(pelo, Paint()..color = const Color(0xFFFACC15));
  }

  void _venom(Canvas canvas) {
    final blanco = Paint()..color = Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(46, 56)
        ..quadraticBezierTo(68, 52, 92, 82)
        ..quadraticBezierTo(62, 92, 46, 56)
        ..close(),
      blanco,
    );
    canvas.drawPath(
      Path()
        ..moveTo(154, 56)
        ..quadraticBezierTo(132, 52, 108, 82)
        ..quadraticBezierTo(138, 92, 154, 56)
        ..close(),
      blanco,
    );
  }

  void _batman(Canvas canvas) {
    final negro = Paint()..color = const Color(0xFF090D16);
    canvas.drawPath(
      Path()
        ..moveTo(48, 56)
        ..lineTo(52, 8)
        ..lineTo(78, 38)
        ..lineTo(122, 38)
        ..lineTo(148, 8)
        ..lineTo(152, 56)
        ..close(),
      negro,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 144), width: 44, height: 22),
      Paint()..color = const Color(0xFFFACC15),
    );
  }

  void _streamerRgb(Canvas canvas, double t) {
    final colorRgb =
        HSLColor.fromAHSL(1.0, (t * 360) % 360, 0.9, 0.6).toColor();
    _auriculares(canvas);
    canvas.drawCircle(const Offset(78, 108), 6, Paint()..color = colorRgb);
  }

  void _catrinaMuertos(Canvas canvas) {
    final coloresFlor = [
      const Color(0xFFFF7A00),
      const Color(0xFFFFB703),
      const Color(0xFFEC4899),
    ];
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(56.0 + i * 22.0, 32),
        11,
        Paint()..color = coloresFlor[i % 3],
      );
    }
    final morado =
        Paint()
          ..color = const Color(0xFF7E22CE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
    canvas.drawCircle(const Offset(74, 80), 15, morado);
    canvas.drawCircle(const Offset(126, 80), 15, morado);
  }

  void _panDeMuerto(Canvas canvas) {
    final pan = Paint()..color = const Color(0xFFD97706);
    canvas.drawCircle(const Offset(100, 22), 11, pan);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(65, 22, 135, 34),
        const Radius.circular(6),
      ),
      pan,
    );
  }

  void _renoNavidad(Canvas canvas) {
    final asta =
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(70, 32), const Offset(50, 6), asta);
    canvas.drawLine(const Offset(130, 32), const Offset(150, 6), asta);
  }

  void _santaNavidad(Canvas canvas) {
    final rojo = Paint()..color = const Color(0xFFDC2626);
    final blanco = Paint()..color = Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(52, 42)
        ..quadraticBezierTo(100, -4, 152, 34)
        ..lineTo(140, 46)
        ..close(),
      rojo,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(48, 36, 146, 52),
        const Radius.circular(10),
      ),
      blanco,
    );
    canvas.drawCircle(const Offset(154, 34), 11, blanco);
  }

  // ── NUEVOS ACCESORIOS ──

  void _ajolote(Canvas canvas) {
    final branquia =
        Paint()
          ..color = const Color(0xFFFF4D8D)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round;
    // 3 branquias a la izquierda y 3 a la derecha
    canvas.drawLine(const Offset(42, 68), const Offset(18, 52), branquia);
    canvas.drawLine(const Offset(38, 82), const Offset(14, 80), branquia);
    canvas.drawLine(const Offset(42, 96), const Offset(20, 106), branquia);

    canvas.drawLine(const Offset(158, 68), const Offset(182, 52), branquia);
    canvas.drawLine(const Offset(162, 82), const Offset(186, 80), branquia);
    canvas.drawLine(const Offset(158, 96), const Offset(180, 106), branquia);
  }

  void _capibara(Canvas canvas) {
    // Mandarina naranja con hojita verde sobre la cabeza
    canvas.drawCircle(
      const Offset(100, 26),
      16,
      Paint()..color = const Color(0xFFFF8C00),
    );
    canvas.drawCircle(
      const Offset(95, 21),
      4,
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    final hoja =
        Path()
          ..moveTo(100, 11)
          ..quadraticBezierTo(116, 2, 118, 14)
          ..quadraticBezierTo(108, 18, 100, 11)
          ..close();
    canvas.drawPath(hoja, Paint()..color = const Color(0xFF22C55E));
  }

  void _taquero(Canvas canvas) {
    // Gorrito blanco de taquero y bandita roja
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(56, 22, 144, 48),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(54, 42, 146, 52),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
    // Moñito rojo en el cuello
    final lazo = Paint()..color = const Color(0xFFDC2626);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(90, 130), width: 18, height: 12),
      lazo,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(110, 130), width: 18, height: 12),
      lazo,
    );
    canvas.drawCircle(
      const Offset(100, 130),
      5,
      Paint()..color = const Color(0xFF991B1B),
    );
  }

  void _electronica(Canvas canvas, double t) {
    // Banda con lupa electrónica y LED parpadeante
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(44, 46, 156, 58),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      const Offset(126, 78),
      16,
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      const Offset(126, 78),
      16,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    final brilloLed = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * 6 * math.pi));
    canvas.drawCircle(
      const Offset(100, 52),
      5.5,
      Paint()..color = const Color(0xFF22C55E).withValues(alpha: brilloLed),
    );
  }

  void _cazadorDemonios(Canvas canvas) {
    // Aretes rectangulares y bufanda/haori a cuadros verde y negro
    final arete = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(34, 88, 44, 110),
        const Radius.circular(3),
      ),
      arete,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(156, 88, 166, 110),
        const Radius.circular(3),
      ),
      arete,
    );
    canvas.drawCircle(
      const Offset(39, 95),
      3,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(
      const Offset(161, 95),
      3,
      Paint()..color = const Color(0xFFEF4444),
    );
    // Cuadritos en el pecho
    for (int i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(64.0 + i * 18, 134, 18, 16),
        Paint()
          ..color =
              i.isEven ? const Color(0xFF10B981) : const Color(0xFF111827),
      );
    }
  }

  void _sombreroPaja(Canvas canvas) {
    final paja = Paint()..color = const Color(0xFFFACC15);
    final pajaBorde =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = const Color(0xFFB45309);
    // Ala del sombrero
    final ala = Rect.fromCenter(
      center: const Offset(100, 44),
      width: 152,
      height: 26,
    );
    canvas.drawOval(ala, paja);
    canvas.drawOval(ala, pajaBorde);
    // Copa
    final copa = Rect.fromCenter(
      center: const Offset(100, 32),
      width: 86,
      height: 44,
    );
    canvas.drawArc(copa, math.pi, math.pi, true, paja);
    canvas.drawArc(copa, math.pi, math.pi, false, pajaBorde);
    // Cinta roja icónica
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(58, 34, 142, 43),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
  }

  void _capitanEscudo(Canvas canvas) {
    // Casco azul con 'A' blanca y escudo circular en el pecho
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(100, 74), radius: 64),
      math.pi * 1.05,
      math.pi * 0.90,
      true,
      Paint()..color = const Color(0xFF1D4ED8),
    );
    // Escudo en la pancita
    const c = Offset(100, 146);
    canvas.drawCircle(c, 21, Paint()..color = const Color(0xFFDC2626));
    canvas.drawCircle(c, 15, Paint()..color = Colors.white);
    canvas.drawCircle(c, 10, Paint()..color = const Color(0xFF1D4ED8));
    canvas.drawCircle(c, 4.5, Paint()..color = Colors.white);
  }

  void _munecoNieve(Canvas canvas) {
    // Sombrero de copa negro con cinta roja y bufanda navideña
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(66, 8, 134, 44),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF18181B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(50, 38, 150, 48),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF18181B),
    );
    canvas.drawRect(
      const Rect.fromLTRB(66, 32, 134, 39),
      Paint()..color = const Color(0xFFDC2626),
    );
    // Bufanda roja
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(56, 120, 144, 135),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(116, 128, 134, 162),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF16A34A),
    );
  }

  void _galletaJengibre(Canvas canvas) {
    // Botones de caramelo y moñito verde navideño
    canvas.drawCircle(
      const Offset(100, 142),
      6,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(
      const Offset(100, 160),
      6,
      Paint()..color = const Color(0xFF22C55E),
    );
    // Glaseado blanco en la cabecita
    final glaseado =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round;
    final onda =
        Path()
          ..moveTo(56, 44)
          ..quadraticBezierTo(70, 34, 84, 44)
          ..quadraticBezierTo(100, 54, 116, 44)
          ..quadraticBezierTo(130, 34, 144, 44);
    canvas.drawPath(onda, glaseado);
  }

  void _estrellaDeseo(Canvas canvas, double t) {
    // Corona de estrella fugaz dorada flotante
    final flota = math.sin(t * 4 * math.pi) * 3;
    final c = Offset(100, 22 + flota);
    final estrella = Path();
    for (int i = 0; i < 8; i++) {
      final r = i.isEven ? 18.0 : 7.5;
      final a = i * (math.pi / 4) - math.pi / 2;
      final p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        estrella.moveTo(p.dx, p.dy);
      } else {
        estrella.lineTo(p.dx, p.dy);
      }
    }
    estrella.close();
    canvas.drawPath(
      estrella,
      Paint()
        ..color = const Color(0xFFFFD700).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(estrella, Paint()..color = const Color(0xFFFFF3B0));
    canvas.drawPath(
      estrella,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xFFFFA000),
    );
  }

  @override
  bool shouldRepaint(covariant _PintorPato oldDelegate) => true;
}
