import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'colores.dart';
import 'pantalla_menu.dart';
import 'pantalla_onboarding_estudiante.dart';

const List<String> kCarrerasTese = [
  'Ing. en Computación',
  'Ing. en Sistemas Computacionales',
  'Ing. Informática',
  'Ing. Mecatrónica',
  'Ing. Industrial',
  'Ing. Electrónica',
  'Ing. Mecánica',
  'Ing. Química',
  'Ing. Bioquímica',
  'Ing. en Gestión Empresarial',
  'Ing. Aeronáutica',
  'Lic. en Contaduría Pública',
  'Otra Área / Administrativo',
];

Future<bool> verificarConexionInternet() async {
  try {
    final result = await InternetAddress.lookup(
      'google.com',
    ).timeout(const Duration(seconds: 4));
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

Future<bool> _necesitaOnboarding(String uid) async {
  final doc =
      await FirebaseFirestore.instance.collection('Usuarios').doc(uid).get();
  final data = doc.data();
  final String? idActual = data?['identificador'] as String?;
  final bool? completadoFlag = data?['perfilCompletado'] as bool?;
  return !doc.exists ||
      completadoFlag == false ||
      (completadoFlag == null &&
          (idActual == null ||
              idActual.trim().length < 4 ||
              idActual == 'Sin Matrícula' ||
              idActual == 'Google Auth'));
}

class LoginEstudianteScreen extends StatefulWidget {
  const LoginEstudianteScreen({super.key});

  @override
  State<LoginEstudianteScreen> createState() => _LoginEstudianteScreenState();
}

class _LoginEstudianteScreenState extends State<LoginEstudianteScreen> {
  final TextEditingController _correoCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _estaCargando = false;
  bool _ocultarPassword = true;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _irARegistro() {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegistroEstudianteScreen()),
    );
  }

  void _irSegunEstadoPerfil(User user, bool necesitaOnboarding) {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                necesitaOnboarding
                    ? OnboardingEstudianteScreen(user: user)
                    : const NavegacionEstudiante(),
      ),
      (route) => false,
    );
  }

  void _mostrarModalRecuperarPassword() {
    final TextEditingController recupCtrl = TextEditingController(
      text: _correoCtrl.text.trim(),
    );
    bool enviando = false;

    showDialog(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder: (contextDialog, setStateDialog) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                title: Row(
                  children: [
                    const Icon(
                      Icons.lock_reset_rounded,
                      color: colorVerdeTese,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Recuperar Contraseña',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Escribe tu correo electrónico registrado y te enviaremos un enlace para crear una nueva contraseña.',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: colorTextoGris,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: recupCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Tu Correo Electrónico',
                        hintText: 'ejemplo@gmail.com',
                        prefixIcon: const Icon(
                          Icons.mail_outline,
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
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: enviando ? null : () => Navigator.pop(ctx),
                    child: Text(
                      'Cancelar',
                      style: GoogleFonts.poppins(
                        color: colorTextoGris,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorVerdeTese,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed:
                        enviando
                            ? null
                            : () async {
                              final correo =
                                  recupCtrl.text.trim().toLowerCase();
                              if (correo.isEmpty || !correo.contains('@')) {
                                _mostrarAlerta(
                                  'Ingresa un correo electrónico válido.',
                                );
                                return;
                              }
                              setStateDialog(() => enviando = true);
                              if (!await verificarConexionInternet()) {
                                setStateDialog(() => enviando = false);
                                _mostrarAlerta(
                                  '📡 Sin conexión a Internet. Conéctate a una red.',
                                );
                                return;
                              }
                              try {
                                await FirebaseAuth.instance
                                    .sendPasswordResetEmail(email: correo)
                                    .timeout(const Duration(seconds: 10));
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);
                                _mostrarMensajeExito(
                                  '¡Listo! Revisa tu bandeja de entrada o spam en $correo 📩',
                                );
                              } on FirebaseAuthException catch (e) {
                                setStateDialog(() => enviando = false);
                                if (e.code == 'user-not-found') {
                                  _mostrarAlerta(
                                    'No hay ninguna cuenta registrada con ese correo.',
                                  );
                                } else {
                                  _mostrarAlerta(
                                    'No se pudo enviar el correo. Verifica que esté bien escrito.',
                                  );
                                }
                              } catch (_) {
                                setStateDialog(() => enviando = false);
                                _mostrarAlerta(
                                  'Error de conexión al enviar el enlace.',
                                );
                              }
                            },
                    child:
                        enviando
                            ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                            : Text(
                              'Enviar enlace',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ],
              );
            },
          ),
    );
  }

  Future<void> _iniciarSesionConGoogle() async {
    setState(() => _estaCargando = true);
    if (!await verificarConexionInternet()) {
      setState(() => _estaCargando = false);
      _mostrarAlerta(
        '📡 Sin conexión a Internet. Conéctate a una red Wi-Fi o datos móviles.',
      );
      return;
    }

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        if (mounted) setState(() => _estaCargando = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential)
          .timeout(const Duration(seconds: 15));
      final User? user = userCredential.user;

      if (user != null) {
        final bool faltaPerfil = await _necesitaOnboarding(user.uid);
        _irSegunEstadoPerfil(user, faltaPerfil);
      }
    } catch (_) {
      _mostrarAlerta(
        'Error al iniciar sesión con Google. Verifica tu conexión.',
      );
    } finally {
      if (mounted) setState(() => _estaCargando = false);
    }
  }

  Future<void> _iniciarSesionCorreo() async {
    final correo = _correoCtrl.text.trim().toLowerCase();
    final password = _passwordCtrl.text.trim();

    if (correo.isEmpty || password.isEmpty) {
      _mostrarAlerta('Por favor escribe tu correo y contraseña.');
      return;
    }

    if (!correo.contains('@') || !correo.contains('.')) {
      _mostrarAlerta(
        'Ingresa un correo electrónico válido (ej. tu.correo@gmail.com).',
      );
      return;
    }

    setState(() => _estaCargando = true);
    HapticFeedback.lightImpact();

    if (!await verificarConexionInternet()) {
      setState(() => _estaCargando = false);
      _mostrarAlerta(
        '📡 No tienes conexión a Internet. Conéctate a una red para iniciar sesión.',
      );
      return;
    }

    try {
      final cred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: correo, password: password)
          .timeout(const Duration(seconds: 12));

      final user = cred.user;
      if (user != null) {
        final bool faltaPerfil = await _necesitaOnboarding(user.uid);
        _irSegunEstadoPerfil(user, faltaPerfil);
      }
    } on FirebaseAuthException catch (e) {
      String mensaje = 'Error al iniciar sesión.';
      if (e.code == 'user-not-found') {
        mensaje =
            'No existe una cuenta con este correo. ¡Regístrate en el botón de abajo!';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        mensaje = 'Correo o contraseña incorrectos.';
      } else if (e.code == 'network-request-failed') {
        mensaje = '📡 Sin conexión estable a Internet. Intenta de nuevo.';
      }
      _mostrarAlerta(mensaje);
    } catch (_) {
      _mostrarAlerta(
        '📡 Tiempo de espera agotado. Verifica tu conexión a Internet.',
      );
    } finally {
      if (mounted) setState(() => _estaCargando = false);
    }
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

  void _mostrarMensajeExito(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: colorExito,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: colorVerdeTese.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: colorVerdeTese,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Iniciar Sesión',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _irARegistro,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.person_add_alt_1_rounded,
                                size: 16,
                                color: colorVerdeTese,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Crear Cuenta',
                                style: GoogleFonts.poppins(
                                  color: colorVerdeTese,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FadeInDown(
                child: Text(
                  '¡Hola de nuevo! 👋',
                  style: GoogleFonts.poppins(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: colorVerdeTese,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Ingresa con tu correo o cuenta Google para pedir sin filas',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13.2,
                  color: colorTextoGris,
                ),
              ),
              const SizedBox(height: 12),
              ZoomIn(
                child: Image.asset(
                  'assets/patito_login.png',
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colorVerdeTese.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _correoCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Correo Electrónico o Institucional',
                        hintText: 'ejemplo@gmail.com',
                        prefixIcon: const Icon(
                          Icons.mail_outline,
                          color: colorVerdeTese,
                        ),
                        filled: true,
                        fillColor: colorFondoCrema,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _ocultarPassword,
                      onSubmitted: (_) => _iniciarSesionCorreo(),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: colorVerdeTese,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultarPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: colorTextoGris,
                          ),
                          onPressed:
                              () => setState(
                                () => _ocultarPassword = !_ocultarPassword,
                              ),
                        ),
                        filled: true,
                        fillColor: colorFondoCrema,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _mostrarModalRecuperarPassword,
                        child: Text(
                          '¿Olvidaste tu contraseña?',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorVerdeTese,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorVerdeTese,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 3,
                        ),
                        onPressed: _estaCargando ? null : _iniciarSesionCorreo,
                        child:
                            _estaCargando
                                ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                                : Text(
                                  'Iniciar Sesión',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'o entra rápido con',
                            style: GoogleFonts.poppins(
                              color: colorTextoGris,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          backgroundColor: Colors.white,
                        ),
                        icon: Image.network(
                          'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/768px-Google_%22G%22_logo.svg.png',
                          height: 22,
                          errorBuilder:
                              (_, __, ___) => const Icon(
                                Icons.g_mobiledata,
                                color: Colors.blue,
                                size: 28,
                              ),
                        ),
                        label: Text(
                          'Continuar con Google',
                          style: GoogleFonts.poppins(
                            color: colorTextoOscuro,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        onPressed:
                            _estaCargando ? null : _iniciarSesionConGoogle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FadeInUp(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: colorAmarilloTese, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: colorAmarilloTese.withValues(alpha: 0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🥚', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(
                            '¿Eres nuevo en TESE Hambreados?',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: colorTextoOscuro,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Crea tu cuenta en 2 pasos, personaliza tu perfil y abre tu huevito de regalo gratis.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: colorTextoGris,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorAmarilloTese,
                            foregroundColor: colorVerdeOscuro,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _irARegistro,
                          icon: const Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 20,
                          ),
                          label: Text(
                            '¡Crear mi cuenta ahora!',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================================
// REGISTRO RÁPIDO (SOLO CREDENCIALES -> PASA AL ONBOARDING)
// ==========================================================
class RegistroEstudianteScreen extends StatefulWidget {
  const RegistroEstudianteScreen({super.key});

  @override
  State<RegistroEstudianteScreen> createState() =>
      _RegistroEstudianteScreenState();
}

class _RegistroEstudianteScreenState extends State<RegistroEstudianteScreen> {
  final TextEditingController _correoCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmPassCtrl = TextEditingController();

  bool _estaCargando = false;
  bool _ocultarPass = true;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _crearCuentaYContinuar() async {
    final correo = _correoCtrl.text.trim().toLowerCase();
    final pass = _passCtrl.text.trim();
    final confirmPass = _confirmPassCtrl.text.trim();

    if (correo.isEmpty || pass.isEmpty || confirmPass.isEmpty) {
      _mostrarAlerta('Completa tu correo y contraseña para continuar.');
      return;
    }

    if (!correo.contains('@') || !correo.contains('.')) {
      _mostrarAlerta('Ingresa un correo electrónico válido.');
      return;
    }

    if (pass.length < 6) {
      _mostrarAlerta('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    if (pass != confirmPass) {
      _mostrarAlerta('Las contraseñas no coinciden. Revisa que sean iguales.');
      return;
    }

    setState(() => _estaCargando = true);
    HapticFeedback.mediumImpact();

    if (!await verificarConexionInternet()) {
      setState(() => _estaCargando = false);
      _mostrarAlerta(
        '📡 No tienes conexión a Internet. Conéctate a una red para crear tu cuenta.',
      );
      return;
    }

    try {
      final UserCredential credencial = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: correo, password: pass)
          .timeout(const Duration(seconds: 12));

      final User? user = credencial.user;
      if (user != null) {
        try {
          await user.sendEmailVerification();
        } catch (_) {}

        await FirebaseFirestore.instance
            .collection('Usuarios')
            .doc(user.uid)
            .set({
              'uid': user.uid,
              'correo': correo,
              'perfilCompletado': false,
              'huevoRegaloReclamado': false,
              'fecha_registro': FieldValue.serverTimestamp(),
              'puntos': 0,
            }, SetOptions(merge: true));

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => OnboardingEstudianteScreen(user: user),
          ),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Error en el registro.';
      if (e.code == 'email-already-in-use') {
        msg = 'Este correo electrónico ya tiene una cuenta registrada.';
      } else if (e.code == 'weak-password') {
        msg = 'La contraseña es muy débil.';
      } else if (e.code == 'invalid-email') {
        msg = 'El formato del correo electrónico no es válido.';
      }
      _mostrarAlerta(msg);
    } catch (_) {
      _mostrarAlerta(
        '📡 Error de red al registrar. Verifica tu conexión a Internet.',
      );
    } finally {
      if (mounted) setState(() => _estaCargando = false);
    }
  }

  void _mostrarAlerta(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: GoogleFonts.poppins(fontSize: 13.5)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondoCrema,
      appBar: AppBar(
        title: Text(
          'Crear Cuenta Nueva',
          style: GoogleFonts.poppins(
            color: colorVerdeTese,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: colorVerdeTese,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              ZoomIn(
                child: Image.asset(
                  'assets/patito_login.png',
                  height: 115,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Primero, tu acceso 🔐',
                style: GoogleFonts.poppins(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: colorVerdeTese,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Crea tu correo y contraseña; enseguida personalizamos tu carrera, alergias y abres tu huevito de regalo 🥚',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.8,
                  color: colorTextoGris,
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colorVerdeTese.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _correoCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Correo Electrónico o Institucional',
                        hintText: 'ejemplo@gmail.com',
                        prefixIcon: const Icon(
                          Icons.alternate_email,
                          color: colorVerdeTese,
                        ),
                        filled: true,
                        fillColor: colorFondoCrema,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _ocultarPass,
                      decoration: InputDecoration(
                        labelText: 'Contraseña (mínimo 6 caracteres)',
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: colorVerdeTese,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultarPass
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: colorTextoGris,
                          ),
                          onPressed:
                              () =>
                                  setState(() => _ocultarPass = !_ocultarPass),
                        ),
                        filled: true,
                        fillColor: colorFondoCrema,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _confirmPassCtrl,
                      obscureText: _ocultarPass,
                      onSubmitted: (_) => _crearCuentaYContinuar(),
                      decoration: InputDecoration(
                        labelText: 'Confirmar Contraseña',
                        prefixIcon: const Icon(
                          Icons.lock_clock_outlined,
                          color: colorVerdeTese,
                        ),
                        filled: true,
                        fillColor: colorFondoCrema,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorVerdeTese,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 4,
                        ),
                        onPressed:
                            _estaCargando ? null : _crearCuentaYContinuar,
                        icon:
                            _estaCargando
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                                : const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                ),
                        label: Text(
                          _estaCargando
                              ? 'Creando cuenta...'
                              : 'Crear Cuenta y Personalizar',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  '¿Ya tienes cuenta? Regresar a Iniciar Sesión',
                  style: GoogleFonts.poppins(
                    color: colorVerdeTese,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
