class AppConfig {
  static const String appName = 'UPTIME Owner';
  static const String tagline = 'Downtime ends here.';
  static const String _flavor = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'development',
  );

  static bool get isDev => _flavor == 'development';
  static bool get isStaging => _flavor == 'staging';
  static bool get isProd => _flavor == 'production';

  static String get apiUrl {
    const override = String.fromEnvironment('API_URL');
    if (override.isNotEmpty) return override;
    return switch (_flavor) {
      'production' => 'https://uptime-backend-38vn.onrender.com/api/v1',
      'staging' => 'https://uptime-backend-38vn.onrender.com/api/v1',
      _ => 'https://uptime-backend-38vn.onrender.com/api/v1',
    };
  }

  static String get wsUrl {
    const override = String.fromEnvironment('WS_URL');
    if (override.isNotEmpty) return override;
    return switch (_flavor) {
      'production' => 'wss://uptime-backend-38vn.onrender.com/ws',
      'staging' => 'wss://uptime-backend-38vn.onrender.com/ws',
      _ => 'wss://uptime-backend-38vn.onrender.com/ws',
    };
  }

  static const String googleMapsKey = String.fromEnvironment('GOOGLE_MAPS_KEY');
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');
  static const String razorpayKey = String.fromEnvironment(
    'RAZORPAY_KEY',
    defaultValue: 'rzp_test_uptime_demo',
  );
}
