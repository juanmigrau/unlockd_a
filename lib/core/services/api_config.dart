const String defaultApiBaseUrl = 'https://api.example.com/v1';
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: defaultApiBaseUrl,
);

const Duration apiTimeout = Duration(seconds: 8);
