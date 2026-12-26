# NexusMobile TI

Aplicación móvil en **Flutter (Dart)** desarrollada para el **Proyecto Integrador — Etapa Tres** de la asignatura *Soluciones de Programación Móvil* (UVM).

## Credenciales autorizadas para evaluación (modo prototipo)
- **Correo:** `ramirez@nexusti.mx`
- **Contraseña:** `Nexus#2026!`

> *Nota:* El registro público está deshabilitado y tras 5 intentos fallidos el acceso se bloquea por 30 segundos. Para un despliegue comercial futuro, la validación local debe migrarse a **Firebase Authentication**.

## Funcionalidades implementadas
- **Modo Oscuro OLED (`#000000`) por defecto** y cambio dinámico a Modo Claro desde cualquier pantalla o desde el interruptor en **Perfil**.
- **5 pantallas** diseñadas en Etapa Dos (`Login`, `Dashboard / Catálogo`, `Detalle y Solicitud`, `Seguimiento de Tickets`, `Perfil e Historial`).
- **Operaciones CRUD completas sobre tickets:**
  - **Create:** Generar orden de trabajo con sucursal, fecha sugerida, urgencia (con sugerencia automática) y observaciones.
  - **Read:** Catálogo con búsqueda/filtros, conteo en vivo de tickets activos e historial concluido.
  - **Update:** Edición de urgencia/observaciones y avance de estado por 4 etapas.
  - **Delete:** Eliminación con diálogo de confirmación explícita.
- **Seguridad:** Verificación SHA-256 con sal (FIPS 180-4), comparación en tiempo constante, bloqueo tras 5 intentos fallidos, guardia de sesión en `HomeShell`, sanitización de entradas y endurecimiento de `AndroidManifest.xml` (`allowBackup="false"`, `usesCleartextTraffic="false"`).
- **Preparación para la nube e IA:** Modelos `toMap()` / `fromMap()` y dependencias de Firebase listas en `pubspec.yaml`.

## Instalación rápida del APK en Android (sin Google Play Store)
1. Ve a la pestaña **Releases** de este repositorio y descarga el archivo `app-debug.apk`.
2. Ábrelo en tu dispositivo Android (habilita temporalmente *Instalar aplicaciones de orígenes desconocidos* si el sistema lo solicita).
3. Inicia sesión con las credenciales autorizadas indicadas arriba y verifica el flujo completo (Crear, Leer, Actualizar y Eliminar tickets).

## Cómo ejecutar el código fuente localmente
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
Para compilar nuevamente el APK:
```bash
flutter build apk --debug
```
