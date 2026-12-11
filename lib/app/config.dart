/// Configuración de compilación.
///
/// El Client ID se pasa al compilar para no dejarlo en el código:
///   flutter run --dart-define-from-file=config.json
/// (ver config.example.json). Sin él, la app funciona solo en modo local y sin
/// catálogo.
abstract final class AppConfig {
  static const malClientId = String.fromEnvironment('MAL_CLIENT_ID');

  /// Debe coincidir con el "App Redirect URL" registrado en MAL y con el
  /// scheme declarado en AndroidManifest.xml.
  static final malRedirectUri = Uri.parse('astrea-animelist://oauth');

  static bool get hasMalClientId => malClientId.isNotEmpty;
}
