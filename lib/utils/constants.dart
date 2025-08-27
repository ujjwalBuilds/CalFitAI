class ApiConstants {
  // Your actual FatSecret API credentials
  static const String clientId = '83492a0f3a1845cb8c3d0754ad6ef0dd';
  static const String clientSecret = '98e7a29c2dc040b0ab856cc992c4a1d3';

  // FatSecret API endpoints
  static const String tokenUrl = 'https://oauth.fatsecret.com/connect/token';
  static const String imageRecognitionUrl = 'https://platform.fatsecret.com/rest/image-recognition/v2';

  // API settings
  static const String region = 'US';
  static const String language = 'en';
  static const int maxImageWidth = 512;
  static const int maxImageHeight = 512;
  static const int imageQuality = 85;

  // Simple validation - since you have real credentials
  static bool get hasValidCredentials {
    return clientId.isNotEmpty && clientSecret.isNotEmpty;
  }
}
