import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuration de l'API Medical.
/// - Web (Chrome) : localhost:8000
/// - Émulateur Android : 10.0.2.2:8000
/// - Device physique : mettre votre IP dans [baseUrl] ci-dessous.
class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api'; // Flutter web → API sur la même machine (évite soucis localhost Windows)
    }
    return 'http://10.0.2.2:8000/api';   // Android emulator → localhost de la machine
    // Pour un appareil physique, remplacez par : 'http://VOTRE_IP:8000/api'
  }
}
