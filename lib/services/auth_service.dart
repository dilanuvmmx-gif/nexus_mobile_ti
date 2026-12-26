import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Usuario autenticado en la sesión activa.
class AuthUser {
  final String email;
  final String displayName;
  final String role;
  final String company;
  final String rfc;
  final DateTime authenticatedAt;

  const AuthUser({
    required this.email,
    required this.displayName,
    required this.role,
    required this.company,
    required this.rfc,
    required this.authenticatedAt,
  });
}

/// Resultado de un intento de autenticación.
class AuthResult {
  final bool success;
  final String? errorMessage;
  final Duration? lockoutRemaining;
  final int attemptsLeft;

  const AuthResult({
    required this.success,
    this.errorMessage,
    this.lockoutRemaining,
    required this.attemptsLeft,
  });
}

/// Servicio de autenticación restringida y controles básicos de seguridad.
///
/// IMPORTANTE PARA PRODUCCIÓN (Google Play Store):
/// Este servicio local utiliza hash SHA-256 con sal y bloqueo contra fuerza
/// bruta únicamente para el prototipo académico sin backend activo.
/// Antes de publicar en Google Play Store, reemplaza `_verifyCredentials`
/// por `FirebaseAuth.instance.signInWithEmailAndPassword(...)` o un servidor
/// OAuth2/JWT, sin almacenar credenciales ni hashes en el cliente.
class AuthService extends ChangeNotifier {
  AuthService._internal();

  static final AuthService instance = AuthService._internal();

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  static const String _salt = 'NexusMobileTI_Salt_v1_2026:';
  static const String _authorizedEmail = 'ramirez@nexusti.mx';
  static const String _authorizedPasswordHash =
      '43990cc94adb7b515692c09f9ae71d447bdda345383324ecce30b26ba339a364';

  AuthUser? _currentUser;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  int get failedAttempts => _failedAttempts;
  int get remainingAttempts =>
      (maxFailedAttempts - _failedAttempts).clamp(0, maxFailedAttempts);

  Duration get lockoutRemaining {
    final until = _lockoutUntil;
    if (until == null) return Duration.zero;
    final diff = until.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isLockedOut => lockoutRemaining > Duration.zero;

  /// Sanitiza entradas de texto eliminando caracteres de control y recortando.
  static String sanitizeText(String input, {int maxLength = 250}) {
    final withoutControl =
        input.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '');
    final trimmed = withoutControl.trim();
    if (trimmed.length > maxLength) {
      return trimmed.substring(0, maxLength);
    }
    return trimmed;
  }

  /// Valida el correo y la contraseña contra las credenciales autorizadas.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    if (isLockedOut) {
      final remaining = lockoutRemaining;
      return AuthResult(
        success: false,
        lockoutRemaining: remaining,
        attemptsLeft: 0,
        errorMessage:
            'Acceso bloqueado temporalmente. Espera ${remaining.inSeconds + 1}s.',
      );
    }

    // Simula latencia de red para evitar enumeración instantánea.
    await Future<void>.delayed(const Duration(milliseconds: 550));

    final normalizedEmail = sanitizeText(email, maxLength: 120).toLowerCase();
    final rawPassword = password.length > 128 ? password.substring(0, 128) : password;

    final emailMatches = _constantTimeEquals(normalizedEmail, _authorizedEmail);
    final candidateHash = sha256Hex('$_salt$rawPassword');
    final passwordMatches =
        _constantTimeEquals(candidateHash, _authorizedPasswordHash);

    if (emailMatches && passwordMatches) {
      _failedAttempts = 0;
      _lockoutUntil = null;
      _currentUser = AuthUser(
        email: _authorizedEmail,
        displayName: 'Ing. Dilan García Ramírez',
        role: 'Enlace TI · Póliza Corporativa Activa',
        company: 'Nexus TI Soluciones S.A. de C.V.',
        rfc: 'NTS260101AB1',
        authenticatedAt: DateTime.now(),
      );
      notifyListeners();
      return const AuthResult(
        success: true,
        attemptsLeft: maxFailedAttempts,
      );
    }

    _failedAttempts += 1;
    if (_failedAttempts >= maxFailedAttempts) {
      _lockoutUntil = DateTime.now().add(lockoutDuration);
      notifyListeners();
      return AuthResult(
        success: false,
        lockoutRemaining: lockoutDuration,
        attemptsLeft: 0,
        errorMessage:
            'Demasiados intentos fallidos. Acceso bloqueado por ${lockoutDuration.inSeconds} segundos.',
      );
    }

    notifyListeners();
    return AuthResult(
      success: false,
      attemptsLeft: remainingAttempts,
      errorMessage:
          'Credenciales incorrectas. Te quedan $remainingAttempts intento(s).',
    );
  }

  /// Cierra la sesión actual y limpia el usuario en memoria.
  void signOut() {
    _currentUser = null;
    notifyListeners();
  }

  /// Reinicia contadores de seguridad (útil para pruebas automatizadas).
  @visibleForTesting
  void resetSecurityState() {
    _currentUser = null;
    _failedAttempts = 0;
    _lockoutUntil = null;
    notifyListeners();
  }

  /// Comparación en tiempo constante para mitigar ataques de temporización.
  static bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    final maxLen = aBytes.length > bBytes.length ? aBytes.length : bBytes.length;
    var diff = aBytes.length ^ bBytes.length;
    for (var i = 0; i < maxLen; i++) {
      final ab = i < aBytes.length ? aBytes[i] : 0;
      final bb = i < bBytes.length ? bBytes[i] : 0;
      diff |= ab ^ bb;
    }
    return diff == 0;
  }

  /// Implementación SHA-256 estándar (FIPS 180-4) en Dart puro.
  static String sha256Hex(String input) {
    final bytes = utf8.encode(input);
    final bitLength = bytes.length * 8;

    // Padding: agregar 0x80, ceros hasta 56 mod 64, y longitud big-endian 64-bit.
    // Se divide en dos enteros de 32 bits para compatibilidad total entre VM y Web.
    final padded = List<int>.from(bytes)..add(0x80);
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    final highBits = bitLength ~/ 0x100000000;
    final lowBits = bitLength & 0xFFFFFFFF;
    padded.addAll([
      (highBits >> 24) & 0xFF,
      (highBits >> 16) & 0xFF,
      (highBits >> 8) & 0xFF,
      highBits & 0xFF,
      (lowBits >> 24) & 0xFF,
      (lowBits >> 16) & 0xFF,
      (lowBits >> 8) & 0xFF,
      lowBits & 0xFF,
    ]);

    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
      0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
      0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
      0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
      0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    const mask = 0xFFFFFFFF;
    int rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & mask;

    final w = List<int>.filled(64, 0);

    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        final j = offset + i * 4;
        w[i] = ((padded[j] << 24) |
                (padded[j + 1] << 16) |
                (padded[j + 2] << 8) |
                padded[j + 3]) &
            mask;
      }
      for (var i = 16; i < 64; i++) {
        final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
        final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & mask;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        final ch = (e & f) ^ ((~e & mask) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & mask;
        final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & mask;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & mask;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & mask;
      }

      h0 = (h0 + a) & mask;
      h1 = (h1 + b) & mask;
      h2 = (h2 + c) & mask;
      h3 = (h3 + d) & mask;
      h4 = (h4 + e) & mask;
      h5 = (h5 + f) & mask;
      h6 = (h6 + g) & mask;
      h7 = (h7 + h) & mask;
    }

    String toHex(int value) => value.toRadixString(16).padLeft(8, '0');
    return '${toHex(h0)}${toHex(h1)}${toHex(h2)}${toHex(h3)}'
        '${toHex(h4)}${toHex(h5)}${toHex(h6)}${toHex(h7)}';
  }
}
