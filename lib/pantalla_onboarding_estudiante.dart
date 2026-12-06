import 'dart:convert';
import 'dart:math' as math;
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:confetti/confetti.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'catalogo_patos.dart';
import 'colores.dart';
import 'pantalla_inicio.dart';
import 'pantalla_login.dart';
import 'pantalla_menu.dart';

const List<String> _kOpcionesAlergia = [
  'Sin restricciones alimentarias 😋',
  'Intolerante a la lactosa 🥛',
  'Alergia a nueces / cacahuate 🥜',
  'Alergia a mariscos 🦐',
  'Sin gluten 🌾',
  'Vegetariano / Sin carne 🥗',
  'Sin picante 🌶️',
];

class OnboardingEstudianteScreen extends StatefulWidget {
  final User user;
  const OnboardingEstudianteScreen({super.key, required this.user});

  @override
  State<OnboardingEstudianteScreen> createState() =>
      _OnboardingEstudianteScreenState();
}

class _OnboardingEstudianteScreenState extends State<OnboardingEstudianteScreen>
    with TickerProviderStateMixin {
  int _paso = 0; // 0: Identidad, 1: Carrera, 2: Alergias, 3: Huevito de Regalo
  bool _guardando = false;

  // Datos del estudiante
  late final TextEditingController _nombreCtrl;
  final TextEditingController _matriculaCtrl = TextEditingController();
  final TextEditingController _telefonoCtrl = TextEditingController();
  final TextEditingController _otraAlergiaCtrl = TextEditingController();

  String _rol = 'Estudiante';
  String _carrera = kCarrerasTese[0];
  final Set<String> _alergiasElegidas = {_kOpcionesAlergia[0]};
  String? _fotoBase64;
  final ImagePicker _picker = ImagePicker();

  // Animación del Huevito de Regalo (Paso 3)
  late final AnimationController _reloj;
  late final AnimationController _huevoCtrl;
  late final AnimationController _destelloCtrl;
  late final ConfettiController _confeti;
  final math.Random _azar = math.Random();

  bool _abriendoHuevo = false;
  bool _huevoRevelado = false;
  PatoSkin? _patoRegalo;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.user.displayName ?? '');
    _reloj = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _huevoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );
    _destelloCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _confeti = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _matriculaCtrl.dispose();
    _telefonoCtrl.dispose();
    _otraAlergiaCtrl.dispose();
    _reloj.dispose();
    _huevoCtrl.dispose();
    _destelloCtrl.dispose();
    _confeti.dispose();
    super.dispose();
  }

  String _construirTextoAlergia() {
    final extra = _otraAlergiaCtrl.text.trim();
    if (_alergiasElegidas.contains(_kOpcionesAlergia[0]) && extra.isEmpty) {
      return _kOpcionesAlergia[0];
    }
    final lista =
        _alergiasElegidas.where((a) => a != _kOpcionesAlergia[0]).toList();
    if (extra.isNotEmpty) lista.add(extra);
    if (lista.isEmpty) return _kOpcionesAlergia[0];
    return lista.join(', ');
  }

  Future<void> _tomarOSubirFoto(ImageSource source) async {
    try {
      final XFile? img = await _picker.pickImage(
        source: source,
        maxWidth: 450,
        maxHeight: 450,
        imageQuality: 60,
      );
      if (img != null && mounted) {
        final bytes = await img.readAsBytes();
        setState(() => _fotoBase64 = base64Encode(bytes));
      }
    } catch (_) {
      _mostrarAlerta('No se pudo cargar la imagen.');
    }
  }

  void _mostrarOpcionesFoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Foto para tu Credencial TESE',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colorTextoOscuro,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: colorFondoCrema,
                      child: Icon(
                        Icons.camera_alt_rounded,
                        color: colorVerdeTese,
                      ),
                    ),
                    title: Text(
                      'Tomarme una foto ahora',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _tomarOSubirFoto(ImageSource.camera);
                    },
                  ),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: colorFondoCrema,
                      child: Icon(
                        Icons.photo_library_rounded,
                        color: colorVerdeTese,
                      ),
                    ),
                    title: Text(
                      'Elegir de mi galería',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _tomarOSubirFoto(ImageSource.gallery);
                    },
                  ),
                  if (_fotoBase64 != null)
                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFEBEE),
                        child: Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                      ),
                      title: Text(
                        'Quitar foto (Usar mi Patito de regalo 🦆)',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Colors.redAccent,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        setState(() => _fotoBase64 = null);
                      },
                    ),
                ],
              ),
            ),
          ),
    );
  }

  void _siguientePaso() {
    HapticFeedback.selectionClick();
    if (_paso == 0) {
      final nombre = _nombreCtrl.text.trim();
      final mat = _matriculaCtrl.text.trim();
      if (nombre.length < 3) {
        _mostrarAlerta('Escribe tu nombre completo para tu credencial.');
        return;
      }
      if (mat.length < 4) {
        _mostrarAlerta(
          _rol == 'Estudiante'
              ? 'Ingresa una matrícula válida (mínimo 4 dígitos).'
              : 'Ingresa un número de empleado válido.',
        );
        return;
      }
      setState(() => _paso = 1);
      return;
    }

    if (_paso == 1) {
      setState(() => _paso = 2);
      return;
    }

    if (_paso == 2) {
      _guardarPerfilYPrepararRegalo();
    }
  }

  void _pasoAnterior() {
    if (_paso == 0) {
      _confirmarSalir();
      return;
    }
    if (_paso < 3) {
      HapticFeedback.selectionClick();
      setState(() => _paso -= 1);
    }
  }

  void _confirmarSalir() {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: Text(
              '¿Salir de la configuración?',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            content: Text(
              'Si sales ahora se cerrará tu sesión y podrás terminar tu perfil cuando vuelvas a entrar.',
              style: GoogleFonts.poppins(fontSize: 13, color: colorTextoGris),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Seguir aquí',
                  style: GoogleFonts.poppins(
                    color: colorVerdeTese,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final navigator = Navigator.of(context, rootNavigator: true);
                  Navigator.pop(ctx);
                  try {
                    await FirebaseAuth.instance.signOut();
                  } catch (_) {}
                  try {
                    await GoogleSignIn().signOut().timeout(
                      const Duration(seconds: 2),
                    );
                  } catch (_) {}
                  if (!navigator.mounted) return;
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const DecisionScreen()),
                    (route) => false,
                  );
                },
                child: Text(
                  'Cerrar sesión',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _guardarPerfilYPrepararRegalo() async {
    setState(() => _guardando = true);
    if (!await verificarConexionInternet()) {
      setState(() => _guardando = false);
      _mostrarAlerta(
        '📡 Sin conexión a Internet. Conéctate a una red para guardar tu perfil.',
      );
      return;
    }

    try {
      final uid = widget.user.uid;
      final nombre = _nombreCtrl.text.trim();
      final matricula = _matriculaCtrl.text.trim();
      final telefono = _telefonoCtrl.text.trim();
      final alergia = _construirTextoAlergia();

      await widget.user.updateDisplayName(nombre);

      final userDocRef = FirebaseFirestore.instance
          .collection('Usuarios')
          .doc(uid);
      final userSnap = await userDocRef.get();
      final yaReclamoHuevo =
          (userSnap.data()?['huevoRegaloReclamado'] as bool?) ?? false;

      await userDocRef.set({
        'uid': uid,
        'nombre_completo': nombre,
        'rol': _rol,
        'identificador': matricula,
        'carrera_area': _carrera,
        'correo': widget.user.email ?? '',
        'telefono': telefono,
        'fotoBase64': _fotoBase64 ?? '',
        'alergia': alergia,
        'perfilCompletado': true,
        if (!userSnap.exists) 'fecha_registro': FieldValue.serverTimestamp(),
        if (!userSnap.exists) 'puntos': 0,
      }, SetOptions(merge: true));

      if (!mounted) return;
      if (yaReclamoHuevo) {
        _irAlMenuPrincipal();
        return;
      }

      setState(() {
        _guardando = false;
        _paso = 3;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _guardando = false);
        _mostrarAlerta('No se pudo guardar tu perfil. Intenta de nuevo.');
      }
    }
  }

  PatoSkin _sortearPatoBienvenida() {
    // Pool generoso para bienvenida: Común (45%), Rara (38%), Épica (17%)
    final activos =
        catalogoPatos
            .where(
              (p) =>
                  p.estaActivoPorTemporada &&
                  p.rareza.index <= Rareza.epica.index,
            )
            .toList();
    final double r = _azar.nextDouble();
    final Rareza rarezaObjetivo =
        r < 0.45 ? Rareza.comun : (r < 0.83 ? Rareza.rara : Rareza.epica);
    final candidatos =
        activos.where((p) => p.rareza == rarezaObjetivo).toList();
    if (candidatos.isNotEmpty) {
      return candidatos[_azar.nextInt(candidatos.length)];
    }
    return activos.isNotEmpty
        ? activos[_azar.nextInt(activos.length)]
        : catalogoPatos.first;
  }

  Future<void> _romperHuevitoRegalo() async {
    if (_abriendoHuevo || _huevoRevelado) return;
    HapticFeedback.mediumImpact();

    final PatoSkin ganado = _sortearPatoBienvenida();

    setState(() {
      _abriendoHuevo = true;
      _patoRegalo = ganado;
    });

    // Guardamos el regalo en Firestore de forma segura (solo 1 vez por cuenta)
    try {
      final uid = widget.user.uid;
      final bool tieneFotoReal = _fotoBase64 != null && _fotoBase64!.isNotEmpty;

      await FirebaseFirestore.instance
          .collection('Usuarios_Perfil')
          .doc(uid)
          .set({
            'patoEquipadoId': ganado.id,
            'usarFotoReal': tieneFotoReal,
            'coleccionPatos': {'estudiante': 1, ganado.id: 1},
            'puntosGastados': 0,
            'puntosGastadosEnGachapon': 0,
          }, SetOptions(merge: true));

      await FirebaseFirestore.instance.collection('Usuarios').doc(uid).set({
        'huevoRegaloReclamado': true,
        'usarFotoReal': tieneFotoReal,
      }, SetOptions(merge: true));
    } catch (_) {}

    // Vibración rítmica mientras se agrieta y estalla
    for (int i = 0; i < 4; i++) {
      Future.delayed(
        Duration(milliseconds: 240 * i),
        HapticFeedback.lightImpact,
      );
    }
    Future.delayed(const Duration(milliseconds: 1080), () {
      if (mounted) HapticFeedback.heavyImpact();
    });

    await _huevoCtrl.forward(from: 0);
    if (!mounted) return;
    await _destelloCtrl.forward(from: 0);
    if (!mounted) return;

    setState(() {
      _abriendoHuevo = false;
      _huevoRevelado = true;
    });
    _destelloCtrl.reverse();
    HapticFeedback.heavyImpact();
    _confeti.play();
  }

  void _irAlMenuPrincipal() {
    HapticFeedback.lightImpact();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const NavegacionEstudiante()),
      (route) => false,
    );
  }

  void _mostrarAlerta(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_paso == 3) {
      return _construirPantallaHuevitoRegalo();
    }

    final double progreso = (_paso + 1) / 4;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pasoAnterior();
      },
      child: Scaffold(
        backgroundColor: colorFondoCrema,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: colorVerdeTese,
              size: 20,
            ),
            onPressed: _guardando ? null : _pasoAnterior,
          ),
          title: Text(
            'Paso ${_paso + 1} de 4',
            style: GoogleFonts.poppins(
              color: colorVerdeTese,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Barra de progreso animada
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: progreso),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder:
                        (_, val, __) => LinearProgressIndicator(
                          value: val,
                          minHeight: 8,
                          backgroundColor: colorVerdeTese.withValues(
                            alpha: 0.14,
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            colorVerdeTese,
                          ),
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: SingleChildScrollView(
                    key: ValueKey('paso_$_paso'),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: switch (_paso) {
                      0 => _pasoIdentidad(),
                      1 => _pasoCarrera(),
                      _ => _pasoAlergias(),
                    },
                  ),
                ),
              ),

              // Botón inferior de acción
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _guardando ? null : _siguientePaso,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _paso == 2 ? colorAmarilloTese : colorVerdeTese,
                      foregroundColor:
                          _paso == 2 ? colorVerdeOscuro : Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon:
                        _guardando
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            )
                            : Icon(
                              _paso == 2
                                  ? Icons.egg_alt_rounded
                                  : Icons.arrow_forward_rounded,
                            ),
                    label: Text(
                      _guardando
                          ? 'Guardando tu perfil...'
                          : (_paso == 2
                              ? '¡Listo! Abrir mi huevito de regalo'
                              : 'Continuar'),
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pasoIdentidad() {
    final bool esEst = _rol == 'Estudiante';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInDown(
          duration: const Duration(milliseconds: 350),
          child: Text(
            '¡Personaliza tu credencial! 🪪',
            style: GoogleFonts.poppins(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: colorVerdeTese,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Usaremos estos datos para entregarte tus pedidos sin confusiones en ventanilla.',
          style: GoogleFonts.poppins(fontSize: 13, color: colorTextoGris),
        ),
        const SizedBox(height: 18),

        // Foto opcional
        Center(
          child: GestureDetector(
            onTap: _mostrarOpcionesFoto,
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: colorVerdeTese, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: colorVerdeTese.withValues(alpha: 0.14),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child:
                            _fotoBase64 != null
                                ? Image.memory(
                                  base64Decode(_fotoBase64!),
                                  fit: BoxFit.cover,
                                )
                                : Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Image.asset(
                                    'assets/patito_login.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: colorAmarilloTese,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 17,
                        color: colorVerdeOscuro,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _fotoBase64 != null
                      ? 'Foto lista (Toca para cambiar)'
                      : 'Foto de perfil (Opcional)',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colorVerdeTese,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Selector rápido de rol
        Text(
          '¿Cuál es tu rol en el TESE?',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: colorTextoOscuro,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children:
              const ['Estudiante', 'Maestro', 'Directivo'].map((r) {
                final sel = _rol == r;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: r == 'Directivo' ? 0 : 8),
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          r,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: sel ? Colors.white : colorVerdeTese,
                          ),
                        ),
                      ),
                      selected: sel,
                      showCheckmark: false,
                      selectedColor: colorVerdeTese,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color:
                            sel
                                ? colorVerdeTese
                                : colorVerdeTese.withValues(alpha: 0.25),
                      ),
                      onSelected: (_) => setState(() => _rol = r),
                    ),
                  ),
                );
              }).toList(),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: colorVerdeTese.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: _nombreCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Nombre Completo',
                  hintText: 'Ej. Axel Guerrero Alonso',
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: colorVerdeTese,
                  ),
                  filled: true,
                  fillColor: colorFondoCrema,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _matriculaCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      esEst
                          ? 'Matrícula (quedará fija)'
                          : 'No. de Empleado (quedará fijo)',
                  hintText: esEst ? 'Ej. 20240001' : 'Ej. 10452',
                  prefixIcon: Icon(
                    esEst ? Icons.badge_outlined : Icons.work_outline,
                    color: colorVerdeTese,
                  ),
                  filled: true,
                  fillColor: colorFondoCrema,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _telefonoCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Teléfono (Opcional)',
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
                    color: colorVerdeTese,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: colorFondoCrema,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pasoCarrera() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInDown(
          duration: const Duration(milliseconds: 350),
          child: Text(
            '¿Qué carrera estudias? 🎓',
            style: GoogleFonts.poppins(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: colorVerdeTese,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Selecciona tu carrera o división en el TESE (quedará registrada en tu credencial).',
          style: GoogleFonts.poppins(fontSize: 13, color: colorTextoGris),
        ),
        const SizedBox(height: 16),
        ...kCarrerasTese.map((carrera) {
          final bool sel = _carrera == carrera;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _carrera = carrera);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: sel ? colorVerdeTese : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color:
                        sel
                            ? colorAmarilloTese
                            : colorVerdeTese.withValues(alpha: 0.16),
                    width: sel ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorVerdeTese.withValues(
                        alpha: sel ? 0.22 : 0.05,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      sel ? Icons.check_circle_rounded : Icons.school_outlined,
                      color: sel ? colorAmarilloTese : colorVerdeTese,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        carrera,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                          color: sel ? Colors.white : colorTextoOscuro,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _pasoAlergias() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInDown(
          duration: const Duration(milliseconds: 350),
          child: Text(
            '¿Alguna alergia o restricción? 🥗',
            style: GoogleFonts.poppins(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: colorVerdeTese,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Esta alerta se enviará automáticamente a la cocina en cada pedido para cuidarte.',
          style: GoogleFonts.poppins(fontSize: 13, color: colorTextoGris),
        ),
        const SizedBox(height: 18),

        Wrap(
          spacing: 8,
          runSpacing: 10,
          children:
              _kOpcionesAlergia.map((opcion) {
                final bool sel = _alergiasElegidas.contains(opcion);
                final bool esSinRestricciones = opcion == _kOpcionesAlergia[0];
                return FilterChip(
                  label: Text(
                    opcion,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : colorTextoOscuro,
                    ),
                  ),
                  selected: sel,
                  selectedColor:
                      esSinRestricciones
                          ? colorVerdeTese
                          : Colors.orange.shade700,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color:
                        sel
                            ? Colors.transparent
                            : colorVerdeTese.withValues(alpha: 0.22),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  onSelected: (checked) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (esSinRestricciones) {
                        _alergiasElegidas
                          ..clear()
                          ..add(opcion);
                        _otraAlergiaCtrl.clear();
                      } else {
                        _alergiasElegidas.remove(_kOpcionesAlergia[0]);
                        if (checked) {
                          _alergiasElegidas.add(opcion);
                        } else {
                          _alergiasElegidas.remove(opcion);
                          if (_alergiasElegidas.isEmpty &&
                              _otraAlergiaCtrl.text.trim().isEmpty) {
                            _alergiasElegidas.add(_kOpcionesAlergia[0]);
                          }
                        }
                      }
                    });
                  },
                );
              }).toList(),
        ),
        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colorVerdeTese.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: TextField(
            controller: _otraAlergiaCtrl,
            onChanged: (val) {
              if (val.trim().isNotEmpty &&
                  _alergiasElegidas.contains(_kOpcionesAlergia[0])) {
                setState(() => _alergiasElegidas.remove(_kOpcionesAlergia[0]));
              }
            },
            decoration: InputDecoration(
              labelText: 'Otra alergia o indicación (Opcional)',
              hintText: 'Ej. Alergia a la fresa, sin cebolla...',
              prefixIcon: const Icon(
                Icons.medical_information_outlined,
                color: colorVerdeTese,
              ),
              filled: true,
              fillColor: colorFondoCrema,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorAmarilloTese.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colorAmarilloTese, width: 1.5),
          ),
          child: Row(
            children: [
              const Text('🥚', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '¡Siguiente paso: tu Huevito Gachapón de Bienvenida gratis para desbloquear tu primer patito!',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colorVerdeOscuro,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═════════════════════ PASO 4: HUEVITO DE REGALO INTERACTIVO ═════════════════════

  Widget _construirPantallaHuevitoRegalo() {
    final primerNombre = _nombreCtrl.text.trim().split(' ').first;
    final pato = _patoRegalo;
    final colorTema =
        (_huevoRevelado && pato != null)
            ? pato.rareza.color
            : colorAmarilloTese;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF150A30),
        body: Stack(
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.15),
                    radius: 1.15,
                    colors: [
                      colorTema.withValues(alpha: 0.42),
                      const Color(0xFF2E1760),
                      const Color(0xFF150A30),
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child:
                      _huevoRevelado && pato != null
                          ? _vistaRegaloRevelado(pato, primerNombre)
                          : _vistaHuevoPorAbrir(primerNombre),
                ),
              ),
            ),

            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _destelloCtrl,
                  builder:
                      (_, __) => Opacity(
                        opacity: _destelloCtrl.value,
                        child: Container(color: const Color(0xFFFFF8DC)),
                      ),
                ),
              ),
            ),

            Align(
              alignment: const Alignment(0, -0.25),
              child: IgnorePointer(
                child: ConfettiWidget(
                  confettiController: _confeti,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  numberOfParticles: 70,
                  gravity: 0.24,
                  colors: const [
                    colorAmarilloTese,
                    Colors.white,
                    Color(0xFF00E5A3),
                    Color(0xFF38B6FF),
                    Color(0xFFFF4D8D),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vistaHuevoPorAbrir(String primerNombre) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: colorAmarilloTese.withValues(alpha: 0.20),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colorAmarilloTese),
          ),
          child: Text(
            '🎁 REGALO DE BIENVENIDA',
            style: GoogleFonts.poppins(
              color: colorAmarilloTese,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '¡Bienvenido, $primerNombre! 🦆',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 26,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Tu cuenta ya está lista. Toca tu huevito Gachapón para desbloquear tu primer patito compañero gratis.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13.5),
        ),
        const SizedBox(height: 28),

        // Huevito animado que se parte en 2
        GestureDetector(
          onTap: _romperHuevitoRegalo,
          child: AnimatedBuilder(
            animation: Listenable.merge([_reloj, _huevoCtrl]),
            builder: (_, __) {
              final t = _reloj.value;
              final p = _huevoCtrl.value;
              final grietas = (p / 0.60).clamp(0.0, 1.0);
              final apertura =
                  p > 0.60 ? ((p - 0.60) / 0.40).clamp(0.0, 1.0) : 0.0;
              final flotar = math.sin(t * 2 * math.pi) * 8 * (1 - grietas);
              final temblor =
                  apertura == 0
                      ? math.sin(p * math.pi * 24) * 7 * grietas
                      : 0.0;
              final giro =
                  apertura == 0
                      ? math.sin(p * math.pi * 18) * 0.20 * grietas
                      : 0.0;
              final colorLuz = _patoRegalo?.rareza.color ?? colorAmarilloTese;

              return Transform.translate(
                offset: Offset(temblor, flotar),
                child: Transform.rotate(
                  angle: giro,
                  child: SizedBox(
                    width: 210,
                    height: 250,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: colorLuz.withValues(
                                  alpha: ((0.35 + 0.45 * grietas) *
                                          (1 - apertura * 0.7))
                                      .clamp(0.0, 1.0),
                                ),
                                blurRadius: 55 + 30 * grietas,
                                spreadRadius: 10 + 12 * grietas,
                              ),
                            ],
                          ),
                        ),
                        CustomPaint(
                          size: const Size(156, 204),
                          painter: _PintorHuevoRegalo(
                            grietas: grietas,
                            apertura: apertura,
                            colorLuz: colorLuz,
                          ),
                        ),
                        if (apertura == 0)
                          Opacity(
                            opacity: (1 - grietas).clamp(0.0, 1.0),
                            child: const Padding(
                              padding: EdgeInsets.only(top: 14),
                              child: Text('🎁', style: TextStyle(fontSize: 44)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 26),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _abriendoHuevo ? null : _romperHuevitoRegalo,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorAmarilloTese,
              foregroundColor: const Color(0xFF150A30),
              elevation: 10,
              shadowColor: colorAmarilloTese.withValues(alpha: 0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            icon: const Icon(Icons.egg_alt_rounded, size: 22),
            label: Text(
              _abriendoHuevo
                  ? '¡Rompiendo cascarón...!'
                  : '¡Tocar y Abrir mi Huevito!',
              style: GoogleFonts.poppins(
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _vistaRegaloRevelado(PatoSkin pato, String primerNombre) {
    final c = pato.rareza.color;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c, ajustarLuzPato(c, 0.14)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '✨ ${pato.rareza.nombre.toUpperCase()} · ${pato.universo.emoji} ${pato.universo.nombre}',
            style: GoogleFonts.poppins(
              color: const Color(0xFF150A30),
              fontWeight: FontWeight.w900,
              fontSize: 11.5,
            ),
          ),
        ),
        const SizedBox(height: 16),

        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 950),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: PatoVista(skin: pato, reloj: _reloj, tamano: 220),
        ),
        const SizedBox(height: 14),

        Text(
          pato.nombre,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          pato.frase,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00E5A3).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF00E5A3)),
          ),
          child: Text(
            '¡Guardado en tu colección y equipado en tu perfil!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF00E5A3),
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ),
        const SizedBox(height: 26),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _irAlMenuPrincipal,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorVerdeTese,
              foregroundColor: Colors.white,
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            icon: const Icon(Icons.restaurant_menu_rounded),
            label: Text(
              '¡Ir al Menú Ahora, $primerNombre! 🍔',
              style: GoogleFonts.poppins(
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PintorHuevoRegalo extends CustomPainter {
  final double grietas;
  final double apertura;
  final Color colorLuz;

  const _PintorHuevoRegalo({
    required this.grietas,
    required this.apertura,
    required this.colorLuz,
  });

  Path _formaHuevo(double w, double h) =>
      Path()
        ..moveTo(w * 0.5, 0)
        ..cubicTo(w * 0.78, 0, w * 1.0, h * 0.38, w * 1.0, h * 0.65)
        ..cubicTo(w * 1.0, h * 0.88, w * 0.78, h, w * 0.5, h)
        ..cubicTo(w * 0.22, h, 0, h * 0.88, 0, h * 0.65)
        ..cubicTo(0, h * 0.38, w * 0.22, 0, w * 0.5, 0)
        ..close();

  List<Offset> _zigZag(double w, double h) => [
    Offset(-w * 0.05, h * 0.49),
    Offset(w * 0.22, h * 0.42),
    Offset(w * 0.40, h * 0.55),
    Offset(w * 0.56, h * 0.43),
    Offset(w * 0.75, h * 0.54),
    Offset(w * 1.05, h * 0.46),
  ];

  void _dibujarCuerpo(Canvas canvas, Size size, double op) {
    final w = size.width;
    final h = size.height;
    final huevo = _formaHuevo(w, h);

    canvas.drawPath(
      huevo,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          radius: 1.08,
          colors: [
            Colors.white.withValues(alpha: op),
            const Color(0xFFFFF5D9).withValues(alpha: op),
            colorAmarilloTese.withValues(alpha: 0.78 * op),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.22, h * 0.14, w * 0.15, h * 0.22),
      Paint()..color = Colors.white.withValues(alpha: 0.78 * op),
    );
    canvas.drawPath(
      huevo,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..color = Colors.white.withValues(alpha: 0.92 * op),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centro = Offset(w * 0.5, h * 0.5);

    if (grietas > 0.2 || apertura > 0) {
      final intensidad = (grietas * 0.5 + apertura * 1.1).clamp(0.0, 1.0);
      final radio = w * (0.55 + apertura * 0.85);
      canvas.drawCircle(
        centro,
        radio,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.85 * intensidad),
              colorLuz.withValues(alpha: 0.65 * intensidad),
              colorLuz.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: centro, radius: radio)),
      );
    }

    if (apertura <= 0.001) {
      _dibujarCuerpo(canvas, size, 1.0);
      if (grietas > 0) {
        final pts = _zigZag(w, h);
        final avance = grietas * (pts.length - 1);
        final fin = avance.floor();
        final path = Path()..moveTo(pts[0].dx, pts[0].dy);
        for (int i = 1; i <= fin && i < pts.length; i++) {
          path.lineTo(pts[i].dx, pts[i].dy);
        }
        if (fin < pts.length - 1) {
          final f = avance - fin;
          path.lineTo(
            pts[fin].dx + (pts[fin + 1].dx - pts[fin].dx) * f,
            pts[fin].dy + (pts[fin + 1].dy - pts[fin].dy) * f,
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10
            ..color = colorLuz.withValues(alpha: 0.9)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        );
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..color = Colors.white,
        );
      }
      return;
    }

    final op = (1.0 - Curves.easeIn.transform(apertura)).clamp(0.0, 1.0);
    final zig = _zigZag(w, h);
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

    if (op > 0.02) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.75 + apertura * h * 0.22);
      canvas.rotate(apertura * 0.16);
      canvas.translate(-w * 0.5, -h * 0.75);
      canvas.clipPath(clipAbajo);
      _dibujarCuerpo(canvas, size, op);
      canvas.restore();

      canvas.save();
      canvas.translate(
        w * 0.5 + apertura * w * 0.22,
        h * 0.30 - apertura * h * 0.52,
      );
      canvas.rotate(-apertura * 0.72);
      canvas.translate(-w * 0.5, -h * 0.30);
      canvas.clipPath(clipArriba);
      _dibujarCuerpo(canvas, size, op);
      canvas.restore();
    }

    for (int i = 0; i < 8; i++) {
      final ang = i * (2 * math.pi / 8) + 0.3;
      final dist = w * (0.2 + apertura * 0.75);
      final pos = Offset(
        centro.dx + math.cos(ang) * dist,
        centro.dy + math.sin(ang) * dist + apertura * apertura * h * 0.2,
      );
      canvas.drawCircle(
        pos,
        4.5 * (1 - apertura) + 1.0,
        Paint()
          ..color = (i.isEven ? Colors.white : colorLuz).withValues(
            alpha: (1 - apertura).clamp(0, 1),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PintorHuevoRegalo oldDelegate) =>
      oldDelegate.grietas != grietas ||
      oldDelegate.apertura != apertura ||
      oldDelegate.colorLuz != colorLuz;
}
