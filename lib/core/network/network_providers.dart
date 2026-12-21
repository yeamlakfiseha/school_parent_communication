// Riverpod wiring for the shared REST client.
//
// The base URL is a build-time setting, so no host or key lives in the source:
//   flutter run --dart-define=USE_REST_API=true \
//               --dart-define=API_BASE_URL=http://10.0.2.2:3000
// `10.0.2.2` is the host machine as seen from the Android emulator.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Address of the school REST service.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:3000',
);

/// Use the REST service instead of the in-memory demo data.
///
/// Off by default so widget tests and the offline walkthrough keep working.
const bool useRestApi = bool.fromEnvironment(
  'USE_REST_API',
  defaultValue: false,
);

/// The one client every data source shares.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = HttpApiClient(baseUrl: apiBaseUrl);
  ref.onDispose(client.close);
  return client;
});
