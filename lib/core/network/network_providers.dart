// Riverpod wiring for the shared REST client.
//
// The base URL is a build-time setting, so no host or key lives in the source:
//   flutter run --dart-define=USE_REST_API=true \
//               --dart-define=API_BASE_URL=http://10.0.2.2:3000
// `10.0.2.2` is the host machine as seen from the Android emulator.
//
// Authentication: the client sends `Authorization: Bearer <token>` when a token
// is available, and stays anonymous when it is not. The token comes from
// [apiAuthTokenProvider], so the sign-in work supplies it in one place and no
// data source changes.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_flavor.dart';
import 'api_client.dart';

/// Active build flavour (`development` or `production`).
final appFlavorProvider = Provider<AppFlavor>((ref) => currentAppFlavor);

/// Address of the school REST service, selected by [appFlavorProvider] unless
/// overridden with `--dart-define=API_BASE_URL=...`.
String get apiBaseUrl => resolveApiBaseUrl();

/// Bearer token from the build settings. Empty means "no fixed token".
///
/// Use it for a manual test against a server that needs a token. A real sign-in
/// must not use this: override [apiAuthTokenProvider] instead.
const String apiTokenFromEnvironment = String.fromEnvironment(
  'API_TOKEN',
  defaultValue: '',
);

/// Use the REST service instead of the in-memory/local demo data.
///
/// Enabled by default for the `development` flavour and off in widget tests.
const bool useRestApi = bool.fromEnvironment(
  'USE_REST_API',
  defaultValue: String.fromEnvironment('FLUTTER_APP_FLAVOR') == 'development',
);

/// The token the REST client sends with each request.
///
/// It returns the session token when the auth work provides one, else the
/// build-time token, else `null` (anonymous call).
final apiAuthTokenProvider = Provider<String?>((ref) {
  if (apiTokenFromEnvironment.trim().isEmpty) return null;
  return apiTokenFromEnvironment.trim();
});

/// The one client every data source shares.
final apiClientProvider = Provider<ApiClient>((ref) {
  final flavor = ref.watch(appFlavorProvider);
  final client = HttpApiClient(
    baseUrl: resolveApiBaseUrl(flavor: flavor),
    readToken: () async => ref.read(apiAuthTokenProvider),
  );
  ref.onDispose(client.close);
  return client;
});
