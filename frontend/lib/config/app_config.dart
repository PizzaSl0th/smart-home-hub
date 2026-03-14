/// Central configuration for the Smart Home Hub app.
/// Change [backendUrl] to point to your deployed backend.
class AppConfig {
  // ── Backend URL ─────────────────────────────────────────────────────────────
  // Dev:        http://localhost:8000
  // Production: https://your-app.railway.app
  static const String backendUrl = 'https://your-app.railway.app';

  // ── App settings ─────────────────────────────────────────────────────────────
  static const String appName = 'Smart Home Hub';

  /// How often the dashboard auto-refreshes (seconds)
  static const int dashboardRefreshSeconds = 30;

  /// How many days of sensor history to show in charts by default
  static const int defaultChartDays = 7;

  /// Low moisture threshold for warning colour (percentage)
  static const double moistureWarningThreshold = 35.0;

  /// Critical moisture threshold for danger colour (percentage)
  static const double moistureDangerThreshold = 20.0;
}
