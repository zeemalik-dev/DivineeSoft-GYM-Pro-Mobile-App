class AppConfig {
  AppConfig._();

  static const String appName = 'DivineeSoft GYM Pro';

  static const String companyName = 'DivineeSoft Technologies Pvt. Ltd.';

  static const String startUrl = 'https://gym.divineesoft.com/';

  static const String memberPortalBaseUrl =
      'https://divineesoft-gympro-production.up.railway.app/api/member-portal';

  static const String adminAuthLoginUrl =
      'https://divineesoft-gympro-production.up.railway.app/api/auth/login';

  static const String trustedHost = 'gym.divineesoft.com';

  static const Set<String> trustedWebViewHosts = {trustedHost};

  static const Duration connectivityTimeout = Duration(seconds: 7);

  static const Duration pageLoadTimeout = Duration(seconds: 35);
}
