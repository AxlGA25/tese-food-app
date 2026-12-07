<div align="center">
  <img src="assets/logo_tesehambreado.png" alt="Logo TESE Hambreados" width="130" />

  # 🦆 TESE Hambreados

  **Plataforma móvil de pedidos en tiempo real para las cafeterías del Tecnológico de Estudios Superiores de Ecatepec (TESE)**

  [![Versión](https://img.shields.io/badge/Versi%C3%B3n-v1.5.0-2b59d1?style=for-the-badge)](https://github.com/AxlGA25/tese-food-app/releases/latest)
  [![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Firebase](https://img.shields.io/badge/Firebase-Firestore%20%26%20Auth-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
  [![Panel Web](https://img.shields.io/badge/Panel%20Docente-En%20Vivo-0f9d58?style=for-the-badge&logo=githubpages&logoColor=white)](https://axlga25.github.io/tese-food-app/)

  <br />

  <a href="https://github.com/AxlGA25/tese-food-app/releases/latest/download/TESE-Hambreados.apk">
    <img src="https://img.shields.io/badge/Descargar%20APK%20Android-TESE--Hambreados.apk-242424?style=for-the-badge&logo=android&logoColor=3DDC84" alt="Descargar APK" />
  </a>
  &nbsp;
  <a href="https://axlga25.github.io/tese-food-app/">
    <img src="https://img.shields.io/badge/Ver%20Bit%C3%A1cora%20y%20Calendario-GitHub%20Pages-2b59d1?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Panel Web en Vivo" />
  </a>
</div>

---

## 🌐 Panel Web en Vivo para Evaluación Docente

Para facilitar la revisión semanal de avances y la trazabilidad del proyecto, el repositorio incluye un **panel web interactivo conectado en tiempo real a la API oficial de GitHub**:

🔗 **Enlace directo:** [https://axlga25.github.io/tese-food-app/](https://axlga25.github.io/tese-food-app/)

### ¿Qué incluye el panel web?
- **Calendario interactivo (Vista Mensual y Semanal):** Muestra día por día y semana por semana quién realizó aportes mediante indicadores de color por integrante, con panel de detalle y enlace directo a cada commit.
- **Gráficas comparativas en vivo:** Avance acumulado del equipo, commits totales por persona y porcentaje real de líneas de código (`++ / --`).
- **Tabla ejecutiva y bitácora filtrable:** Búsqueda por integrante, tipo de aporte (código, documentación, recursos, Git/pruebas) o hash de commit.
- **Diseño responsivo y exportación a PDF:** Adaptado a celular y computadora, con botón de impresión limpia a PDF para entregas académicas.

---

## 📱 Acerca de la Aplicación

**TESE Hambreados** optimiza la experiencia de compra en las cafeterías del campus, reduciendo filas y tiempos de espera mediante pedidos desde el celular, seguimiento en tiempo real y un sistema de gamificación estudiantil.

### ✨ Funcionalidades Principales

#### 🎓 Módulo Estudiante
- **Onboarding guiado en 4 pasos:** Registro ágil con correo institucional o **Google Sign-In**, selección de carrera TESE, registro de alergias/restricciones alimentarias y **huevito Gachapón de bienvenida gratis**.
- **Menú interactivo y carrito inteligente:** Catálogo con fotografías de platillos, variantes, notas para cocina y validación atómica de inventario en Cloud Firestore.
- **Seguimiento en vivo y alertas ¡CUAC!:** Estado del pedido en tiempo real, credencial estudiantil con datos académicos protegidos e historial de pedidos.
- **Multiverso Gachapón (47 Patitos HD):**
  - 47 skins coleccionables dibujadas en `CustomPainter` con brillos, animaciones y auras celestiales para premios Míticos, Legendarios y Jackpot.
  - Cajas de suministros temáticas, tiradas `x1`, `x3` y `x5`, animación de ruptura de huevitos en dos mitades, cinemática dorada estilo 5★ y reembolso del 60% en repetidos.

#### 🍳 Módulo Cafetería & Administración
- **Kitchen Display System (KDS):** Terminal de comandas en tiempo real con alertas visuales de alergias alimentarias del alumno.
- **Control de acceso por QR de un solo uso:** Seguridad de sesión en 1 dispositivo para personal de cafetería.
- **Panel Administrativo y Supervisión:** Corte de caja interactivo, gestión de catálogo/inventario y buzón de quejas y sugerencias.

#### 🔒 Privacidad y Gobernanza
- **Módulo de Privacidad:** Prototipo web y documentación de lineamientos de privacidad de datos.
- **Protección de la rama `main`:** Reglas activas (*Branch Ruleset*) que bloquean borrados accidentales, impiden *force pushes* y exigen revisión mediante **Pull Request** antes de integrar cambios a producción.

---

## 🛠️ Stack Tecnológico

| Capa | Tecnología |
| :--- | :--- |
| **Frontend Móvil** | Flutter & Dart (`CustomPainter`, animaciones nativas) |
| **Backend & Base de Datos** | Firebase Authentication, Cloud Firestore (tiempo real) |
| **Panel Web Docente** | HTML5, CSS3, JavaScript Vanilla, Chart.js, GitHub REST API, GitHub Pages |
| **Control de Versiones** | Git, GitHub (Branch Protection, Releases, Tags) |

---

## 👥 Equipo de Desarrollo (Integrantes Activos)

| Integrante | Usuario GitHub | Rol y Contribuciones Principales |
| :--- | :--- | :--- |
| **Axel Guerrero Alonso** | [`@AxlGA25`](https://github.com/AxlGA25) | **Líder de Proyecto** · Arquitectura Flutter/Firebase, KDS, Gachapón HD (47 patitos), Onboarding con regalo, supervisión Admin, Releases, protección de rama y Panel Web Docente. |
| **Dana Patricia Calderón García** | [`@danapati3722`](https://github.com/danapati3722) | **Co-Desarrolladora Flutter & UI/UX** · Rediseño visual pastel, Panel Administrativo, QR de un solo uso, Corte de Caja interactivo, Buzón de Quejas, Cajas Gachapón, ícono oficial y documentación. |
| **Alan Andrés Prado Bravo** | [`@AlanAPrado11`](https://github.com/AlanAPrado11) | **Desarrollo & Privacidad** · Implementación de `modelo_producto.dart` con lógica de descuentos, catálogo visual (15 imágenes de platillos) y módulo web/reporte de privacidad. |
| **Antonio Flores Godínez** | [`@antoniofloresgodinez`](https://github.com/antoniofloresgodinez) | **Documentación** · Cargas de seguimiento y documentación en repositorio. |
| **Cristian Ortega Cruz** | [`@cristianortega212002-crypto`](https://github.com/cristianortega212002-crypto) | **Documentación** · Cargas de seguimiento y documentación en repositorio. |

---

## 🚀 Instalación y Ejecución Local

### Requisitos previos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x o superior)
- Android Studio / VS Code con extensiones de Flutter y Dart
- Git instalado

### Pasos
```bash
# 1. Clonar el repositorio
git clone [https://github.com/AxlGA25/tese-food-app.git](https://github.com/AxlGA25/tese-food-app.git)
cd tese-food-app

# 2. Instalar dependencias de Flutter
flutter pub get

# 3. Ejecutar la aplicación en emulador o dispositivo físico
flutter run
