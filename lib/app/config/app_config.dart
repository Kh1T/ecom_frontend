class AppConfig {
  static const String mapsApiKey = '';
  static const String apiBaseUrl = '';

  // ── Auth ────────────────────────────────────────
  static const String signIn = '/api/auth/sign-in';
  static const String signUp = '/api/auth/sign-up';
  static const String me = '/api/auth/me';

  /// Prefix used in the Authorization header.
  /// Set to '' (empty string) if the backend expects just the raw token.
  static const String authTokenPrefix = '';

  // ── Products ────────────────────────────────────
  static const String products = '/api/v1/products';
  static const String adminProducts = '/api/v1/admin/products';

  // ── Home ────────────────────────────────────────
  static const String home = '/home';

  /// Mock images and product data are already local paths.
  static String resolveUrl(String path) => path.trim();
}
