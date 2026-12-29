class Config {
  // Sobreescribir con: flutter run --dart-define=API_BASE_URL=http://<IP-laptop>:3000
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static String absoluteUrl(String relative) {
    if (relative.startsWith('http')) return relative;
    return '$apiBaseUrl$relative';
  }
}
