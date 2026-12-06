<div align="center">

# 🦆🍔 TESE Hambreados

**Plataforma móvil multi-sucursal en tiempo real para pedidos anticipados, terminales de cocina (KDS), panel administrativo y gamificación estudiantil en el Tecnológico de Estudios Superiores de Ecatepec (TESE).**

[![Versión Oficial](https://img.shields.io/badge/Release-v1.3.2-00A650?style=for-the-badge&logo=github)](https://github.com/AxlGA25/tese-food-app/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.7+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.7+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Realtime_Cloud-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)

<br>

[![Descargar APK para Android](https://img.shields.io/badge/📲_DESCARGAR_APK_(ANDROID)-v1.3.2-00A650?style=for-the-badge&logo=android&logoColor=white)](https://github.com/AxlGA25/tese-food-app/releases/latest/download/TESE-Hambreados.apk)

*«Sin filas, más receso para ti.»*

</div>

---

## 📖 Descripción del Proyecto

**TESE Hambreados** nace para erradicar las largas filas durante el receso en las cafeterías y kioskos del **Tecnológico de Estudios Superiores de Ecatepec**. Permite a la comunidad estudiantil, docente y administrativa explorar el menú real de cada sucursal del campus, personalizar ingredientes, alertar sobre alergias médicas y recibir una notificación sonora (**¡CUAC!**) en cuanto su orden está lista para recoger en ventanilla.

Paralelamente, dota al personal de cada cafetería de una **Terminal de Cocina (KDS - Kitchen Display System)** aislada por sucursal con corte de caja interactivo y acceso QR de 1 dispositivo, además de un **Panel de Administración** para supervisión general y atención de quejas.

---

## 📲 Descargar e Instalar en Android

1. Haz clic en el botón verde **📲 DESCARGAR APK (ANDROID)** arriba (o entra a la sección de [Releases](https://github.com/AxlGA25/tese-food-app/releases/latest)).
2. Abre el archivo `TESE-Hambreados.apk` desde las descargas de tu celular.
3. Si Android solicita permiso, activa **Instalar aplicaciones de orígenes desconocidos** y confirma la instalación.

---

## 🚀 Características Principales (v1.3.2)

### 🧑‍🎓 1. Módulo Estudiante
- **Bienvenida Minimalista Pastel (`FondoOndasPremium`):** Animaciones multicapa a 60 FPS con ondas orgánicas, filetes dorados y cápsulas flotantes de alimentos.
- **Autenticación Universal e Institucional:** Inicio de sesión y registro con correo electrónico o **Google Sign-In**, recuperación de contraseña (`sendPasswordResetEmail`) y catálogo completo de carreras del TESE.
- **Guía Rápida Interactiva (Onboarding & Mini-Tutorial):** Recorrido deslizable protagonizado por el Patito TESE para orientar a usuarios de nuevo ingreso.
- **Catálogo Multi-Sucursal en Tiempo Real:** Filtrado por local (*Cafetería Central, Kiosko Sistemas, Kiosko Biblioteca*), categoría (*Desayunos, Comida, Bebidas, Postres*), fotos sincronizadas y buscador dinámico con stock en vivo.
- **Personalización de Ingredientes y Alergias:** Selección por ingrediente (*Normal ➔ Sin ➔ Extra*) e inyección automática de alertas médicas configuradas en el perfil del alumno.
- **Carrito Inteligente (`_GrupoCarrito`):** Agrupación de platillos idénticos con controles topados al stock real, *Swipe-to-Delete* y candado preventivo anti-mezcla de sucursales.
- **Perfil Estudiantil Protegido e Información del Alumno:** Credencial digital con datos académicos bloqueados de solo lectura, vista desplegable de **Información del Alumno** (resumen de consumo, puntos e historial cronológico de pedidos), selector de foto real o patito compañero y **Buzón de Quejas y Sugerencias** con respuestas de Administración.
- **Seguimiento en Segundo Plano y Alerta ¡CUAC!:** Servicio nativo de monitoreo (`ongoing: true`) con vibración háptica, confeti y efecto de sonido (`cuac.mp3`).

### 🦆 2. Multiverso Gachapón HD (Cajas de Suministros)
- **Sistema de Cajas por Niveles y Temáticas:**
  - **📦 Suministro Multiverso (50 pts):** Todo el catálogo activo con probabilidades estándar.
  - **🎓🕷️🎸🎄 Cajas Temáticas (80 pts):** *Carreras TESE*, *Héroes & Cómics*, *Anime & Ídolos* y *Evento de Temporada* (Día de Muertos / Navidad según el mes), con mejores tasas para Raras, Épicas y Míticas.
  - **👑 Suministro VIP Dorado (150 pts):** 0% Comunes (mínimo Rara garantizada) y hasta 5x probabilidad de Legendaria y Jackpot.
- **Apertura Múltiple (`x1`, `x3` y `x5`):**
  - **x1 (Ruleta):** Animación de caja y ruleta horizontal clásica.
  - **x3 y x5 (Supply Drop):** Tarjetas selladas con aura de rareza, revelación al toque y botón **Revelar Todo**, con bono de rareza garantizada en paquetes de 5.
- **Reembolso del 60% en Repetidos:** Devuelve automáticamente el 60% de los puntos por cada patito repetido y sincroniza el saldo de forma atómica con Firestore.
- **37 Skins Vectoriales HD (`CustomPainter`):** Dibujadas 100% por código con animaciones vivas (respiración, aleteo y parpadeo), divididas en **5 Universos** (*Carreras TESE, Héroes & Cómics, Anime & Ídolos, Míticos & Clásicos, Evento de Temporada*) más el **Pato Jackpot Lotería TESE (0.01%)**.

### 👨‍🍳 3. Módulo Cafetería / Terminal de Cocina (KDS)
- **Seguridad Reforzada (2FA + Acceso QR 1-Dispositivo):** Protección mediante Código de Sucursal + PIN Maestro de 6 dígitos con bloqueo anti-fuerza bruta y control de sesión por QR.
- **Comandas Aisladas en Tiempo Real:** Gestión exclusiva por sucursal con filtros rápidos (*Todos, Nuevos, En Cocina, Listos*), cronómetro de espera y alerta visual de alergias.
- **Corte de Caja Interactivo:** Resumen financiero en tiempo real de ventas y pedidos completados por turno.
- **Control de Existencias y Fotografía:** Alta, edición y baja de platillos con hasta **3 fotografías sincronizadas**, ajuste rápido de stock `[-]` / `[+]` y bloqueo automático de agotados.
- **Reputación Exclusiva por Sucursal:** Panel de reseñas y promedio de estrellas filtrado por los platillos de cada kiosko.

### 🛡️ 4. Panel de Administración y Supervisión
- **Supervisión Global:** Monitoreo centralizado de sucursales, operación y métricas generales del campus.
- **Atención al Buzón de Quejas:** Lectura y respuesta directa a incidencias y sugerencias enviadas por los estudiantes, reflejadas en tiempo real en su perfil.

---

## 🛠️ Stack Tecnológico

| Capa | Tecnologías e Implementación |
| :--- | :--- |
| **Framework & Lenguaje** | Flutter SDK `^3.7.2` • Dart (Arquitectura reactiva multiplataforma Android / iOS) |
| **Backend & Cloud (BaaS)** | **Firebase Authentication** (Email/Password & Google Sign-In) • **Cloud Firestore** (Streams NoSQL en tiempo real) |
| **UI, Animaciones & Gráficos** | `CustomPainter` (Gráficos vectoriales 2D/3D-Kawaii y ondas Bézier) • `animate_do` • `google_fonts` (Poppins) • `curved_navigation_bar` • `confetti` • `awesome_snackbar_content` |
| **Hardware & Nativos** | `flutter_local_notifications` • `audioplayers` (`cuac.mp3` / `exito.mp3`) • `image_picker` (Cámara y Galería) • `HapticFeedback` |
| **Diseño & Versionado** | CorelDRAW (Mascota oficial y assets propios) • Git & GitHub (Versionado Semántico) |

---

## 📂 Estructura de Directorios (`lib/`)

```text
lib/
├── main.dart                        # Inicialización de Firebase Core, tema global y punto de entrada
├── colores.dart                     # Paleta institucional TESE, tonos pastel y tokens de diseño
├── modelos.dart                     # Modelos principales y serialización con Cloud Firestore
├── modelo_producto.dart             # Estructura extendida de productos e inventario
├── catalogo_patos.dart              # Catálogo de 37 skins, universos, rarezas y motor CustomPainter
├── pantalla_inicio.dart             # Splash Screen, ondas animadas multicapa y selección de rol
├── pantalla_login.dart              # Login, Registro abierto, Google Auth y recuperación de contraseña
├── pantalla_menu.dart               # Catálogo estudiantil, Mini-Tutorial, vigilante de órdenes y Mis Pedidos
├── pantalla_detalle_platillo.dart   # Galería de fotos, personalización de ingredientes y control de stock
├── pantalla_pedido.dart             # Carrito agrupado, confirmación, Sala de Espera en vivo y Reseñas
├── pantalla_perfil.dart             # Credencial TESE, Información del Alumno, alergias, Gachapón y avatar
├── pantalla_gachapon.dart           # Cajas de Suministros, apertura x1/x3/x5, ruleta, reembolso 60% e inspección HD
├── pantalla_buzon_quejas.dart       # Buzón de Quejas y Sugerencias con seguimiento de respuestas
├── pantalla_acceso_qr.dart          # Validación y control de seguridad QR para 1 dispositivo
├── pantalla_admin.dart              # Panel de Administración, supervisión y atención de quejas
├── cafeteria.dart                   # Login Local 2FA, KDS de comandas, corte de caja y reseñas por sucursal
├── tab_menu_cafeteria.dart          # Gestión interactiva de menú, fotos y stock para cafeterías
└── servicio_notificaciones.dart     # Configuración de notificaciones nativas Android y monitoreo activo
```

---

## 🔑 Credenciales de Prueba (Terminales de Cocina KDS)

Para evaluar el aislamiento de sucursales en el módulo **Soy Cafetería / Kiosko** (también disponibles desde el botón de ayuda **Códigos** dentro de la app):

| Sucursal del Campus | Código de Sucursal | PIN Maestro (6 dígitos) |
| :--- | :---: | :---: |
| 🖥️ **Kiosko Sistemas** | `KS-SISTEMAS` | `849201` |
| 📚 **Kiosko Biblioteca** | `KB-BIBLIO` | `715309` |
| 🍽️ **Cafetería Central** | `CC-CENTRAL` | `938420` |

---

## 📦 Historial de Versiones (Changelog Completo)

### 🚀 Producción (`v1.x`)
- **`v1.3.2`** — Cajas de Suministros Gachapón (Estándar, Temáticas y VIP), apertura múltiple (`x1`, `x3`, `x5`) con bono garantizado, visor de probabilidades y reembolso automático del 60% en repetidos.
- **`v1.3.1`** — Restauración de acceso a Gachapón en Perfil, bloqueo de edición de datos académicos y nueva vista de *Información del Alumno* con historial de pedidos.
- **`v1.3.0`** — Supervisión Admin, Menú Interactivo, fotos sincronizadas y Mini-Tutorial integrado.
- **`v1.2.0`** — Panel Admin, seguridad QR de 1 dispositivo, Corte de Caja Interactivo y Buzón de Quejas.
- **`v1.1.0`** — Nueva interfaz pastel, patito compañero en perfil y mejoras en Terminal KDS.
- **`v1.0.0`** — **Official Production Release:** Lanzamiento oficial de *TESE Hambreados*.

### 🧪 Fase Beta (`v0.21.0-beta` a `v0.28.0-beta`)
- **`v0.28.0-beta`** — Multiverso Gachapón (Insulini & Marvel), Guía de Cocina y filtro de reseñas.
- **`v0.27.0-beta`** — Multiverso Gachapón, Onboarding Guiado UX y Carrito Inteligente.
- **`v0.26.0-beta`** — Terminales de cocina multi-sucursal con doble factor PIN, aislamiento de comandas y corrección de *overflows*.
- **`v0.25.0-beta`** — Google Sign-In nativo con SHA-1, onboarding obligatorio de matrícula y aislamiento estricto de cuentas.
- **`v0.24.0-beta`** — Autenticación institucional TESE, auto-login, descuento automático de inventario y trazabilidad médica.
- **`v0.23.0-beta`** — Notificaciones nativas en bandeja Android, alerta sonora de marca (**¡CUAC!**), transiciones fluidas y credencial de perfil enriquecida.
- **`v0.22.0-beta`** — Captura fotográfica autónoma, compresión ligera en cliente y galería deslizable de platillos.
- **`v0.21.0-beta`** — Promoción a fase BETA: ranking ponderado de platillos, muro de opiniones para cocina y flujo *end-to-end* completado.

### 🛠️ Fase Alpha (`v0.0.3` a `v0.20.0-alpha`)
- **`v0.20.0-alpha`** — Pantalla de confirmación patito verde, persistencia de reseñas, gestión de historial y catálogo simplificado.
- **`v0.19.0-alpha`** / **`v0.18.3-alpha`** — Lectura defensiva de campos en Firestore y estabilización del menú de cafetería.
- **`v0.18.2-alpha`** — Corrección de navegación post-pedido y optimización de consulta de pedidos.
- **`v0.18.1-alpha`** — Integración de Firebase y `StreamBuilders` en progreso.
- **`v0.18.0-alpha`** — Conexión de catálogo a Cloud Firestore en tiempo real.
- **`v0.17.0-alpha`** — Creación e inicialización de Cloud Firestore.
- **`v0.16.0-alpha`** — Configuración de Firebase, Firebase BoM y corrección de compatibilidad en Gradle.
- **`v0.15.0-alpha`** — Personalización de ingredientes, historial de tickets y modal de reseñas (*Feedback*).
- **`v0.14.1-alpha`** — Corrección de ciclo de vida del audio y limpieza de linter.
- **`v0.13.0-alpha`** — Pantalla de confirmación de compra y pestaña de historial de pedidos.
- **`v0.11.0-alpha`** — Experiencia de usuario avanzada estilo *Food Delivery* (fichas, ratings y *stepper*).
- **`v0.10.0-alpha`** — Modularización profunda y arquitectura limpia del proyecto.
- **`v0.9.0-alpha`** — Rediseño UI/UX, buscador en tiempo real, navegación curva y optimización de memoria.
- **`v0.8.0-alpha`** — Sincronización de rama principal (`main`).
- **`v0.7.2-alpha`** — Rediseño Premium con *Custom Background Mesh* y Splash Screen.
- **`v0.7.1-alpha`** — Rediseño visual UI/UX con Carrusel, GNav y alertas *Awesome*.
- **`v0.7.0-alpha`** — Integración de assets gráficos (Patitos Chef) en el Dashboard del Local.
- **`v0.6.0-alpha`** — Ventana modal de detalles completos del pedido para locales.
- **`v0.5.0-alpha`** — Selección de método de pago (*Efectivo / Terminal*) en el carrito.
- **`v0.4.1-alpha`** — Sistema de gestión de menú para locales y `BottomNavigationBar`.
- **`v0.4.0_alpha`** — Sincronización de repositorio local con GitHub.
- **`v0.3.0_alpha`** — Creación del formulario de registro para estudiantes.
- **`v0.2.3_alpha`** — Configuración de *Launcher Icon* y Logo Splash.
- **`v0.2.2`** — Generador de códigos de orden y sala de espera dinámica.
- **`v0.2.1`** — Animaciones, fuente Poppins y lógica interactiva del carrito.
- **`v0.1.0-alpha`** — Diseño de interfaz inicial, login y enrutamiento.
- **`v0.0.3`** — Solución a error de compatibilidad entre Java y Gradle.

---

## ⚙️ Cómo ejecutar este proyecto localmente

1. **Requisitos previos:** Tener instalado [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.7.2`) y **Java 17 (JDK)**.
2. **Clonar este repositorio:**
   ```bash
   git clone [https://github.com/AxlGA25/tese-food-app.git](https://github.com/AxlGA25/tese-food-app.git)
   ```
3. **Entrar a la carpeta del proyecto:**
   ```bash
   cd tese-food-app
   ```
4. **Instalar las dependencias:**
   ```bash
   flutter pub get
   ```
5. **Ejecutar en emulador o dispositivo físico:**
   ```bash
   flutter run
   ```
6. **Generar APK de producción (Opcional):**
   ```bash
   flutter build apk --release
   ```

---

## 👥 Equipo de Desarrollo

Proyecto desarrollado con orgullo en el **Tecnológico de Estudios Superiores de Ecatepec (TESE)** por:

- **Axel Guerrero Alonso** — *Arquitectura de Software, Backend en Firebase, Motor Gráfico CustomPainter & Full-Stack Flutter* ([@AxlGA25](https://github.com/AxlGA25))
- **Dana Patricia Calderón García** — *Diseño UI/UX, Identidad Visual, Flujos de Experiencia Estudiantil & Co-Desarrollo Flutter* ([@danapati3722](https://github.com/danapati3722))
