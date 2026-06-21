class ApiConfig {
  static const String baseUrl = "http://10.0.2.2:8080/api/v1";
  // Base URL used to serve static media. Set to include API prefix if your files are
  // served under the API (e.g. /api/v1/uploads). Use 10.0.2.2 for Android emulator.
  static const String baseImageUrl = "http://10.0.2.2:8080/api/v1";

  static const int connectTimeout = 10000;
  static const int receiveTimeout = 10000;
}
