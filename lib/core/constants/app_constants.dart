class AppConstants {
  // =========================
  // API Endpoints
  // =========================
  static const String graphQLEndpoint =
      'https://salesc.greenmarketing.us:8081/graphql';

  // =========================
  // SharedPreferences Keys
  // =========================
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String isLoggedInKey = 'is_logged_in';

  // =========================
  // Facebook / WhatsApp Integration
  // =========================




  // Facebook App (Production)
  static const String facebookAppId = '350573889779581';
  static const String facebookAppSecret = '4071e08a750099190ff5c9b0aa063069'; // Production secret
  static const String facebookRedirectUri =
      'https://app.kuikwit.com/settings/facebook';
  static const String instagramRedirectUri =
      'https://app.kuikwit.com/settings/instagram';
  static const String facebookConfigId = '335095656328454';

  // WhatsApp Integration (Separate from FB/Insta)
  // Matches React express.json development config
  static const String whatsappAppId = '182095643716855';       // Dev App ID (matches React)
  static const String whatsappAppSecret = '5b84f6b082ac1cef631126802976275c'; // Dev App Secret (matches React)
  static const String whatsappConfigId = '1363743121881761';   // WhatsApp-specific Config ID

  // 🔥 WhatsApp Redirect URI (MUST match Facebook console)
  static const String whatsappRedirectUri =
      'https://salesc.greenmarketing.us:8081/auth/facebook/callback';

  // Stripe
  static const String stripePubKey = 'pk_test_51QO3A8KvX8ai50ycZdIKIY5lv3cs2HJLNH8IpdfaNU3ZcwoZU5Pc2Fp5eFA8DCYOQVLiH6btA012jhohMiMfQoJq007lfJzQWp';

  // If you are using deep linking instead (recommended for mobile)
  // Example:
  // static const String whatsappRedirectUri =
  //     'myapp://whatsapp-auth-callback';

  // =========================
  // App Colors
  // =========================
  static const int primaryColor = 0xff4D1277;
  static const int errorColor = 0xffFF2C2C;
  static const int textColor = 0xff272525;
  static const int secondaryTextColor = 0xff838383;

  // =========================
  // Timeouts
  // =========================
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}
