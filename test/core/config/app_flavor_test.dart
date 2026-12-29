import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/config/app_flavor.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/network_providers.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

void main() {
  group('resolveAppFlavor', () {
    test('defaults to dev when unspecified or empty', () {
      expect(resolveAppFlavor(flavorName: ''), AppFlavor.dev);
      expect(resolveAppFlavor(), AppFlavor.dev);
    });

    test('parses dev and prod case-insensitively', () {
      expect(resolveAppFlavor(flavorName: 'dev'), AppFlavor.dev);
      expect(resolveAppFlavor(flavorName: 'DEV'), AppFlavor.dev);
      expect(resolveAppFlavor(flavorName: 'prod'), AppFlavor.prod);
      expect(resolveAppFlavor(flavorName: 'PROD'), AppFlavor.prod);
    });

    test('throws ArgumentError on unknown flavour', () {
      expect(() => resolveAppFlavor(flavorName: 'staging'), throwsArgumentError);
    });
  });

  group('endpoint and emulator selection by flavour', () {
    test('dev flavour enables emulators and selects local test server', () {
      expect(AppFlavor.dev.useEmulators, isTrue);
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.dev, isAndroid: true),
        'http://10.0.2.2:3000',
      );
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.dev, isAndroid: false),
        'http://127.0.0.1:3000',
      );
    });

    test('prod flavour disables emulators and selects real endpoint', () {
      expect(AppFlavor.prod.useEmulators, isFalse);
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.prod, isAndroid: true),
        productionApiBaseUrl,
      );
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.prod, isAndroid: false),
        productionApiBaseUrl,
      );
    });

    test('explicit API_BASE_URL override wins for any flavour', () {
      expect(
        resolveApiBaseUrl(
          flavor: AppFlavor.prod,
          overrideUrl: 'https://custom.example.com',
        ),
        'https://custom.example.com',
      );
    });

    test('apiClientProvider uses flavour-selected base URL', () {
      final devContainer = ProviderContainer(
        overrides: [appFlavorProvider.overrideWithValue(AppFlavor.dev)],
      );
      addTearDown(devContainer.dispose);
      final devClient = devContainer.read(apiClientProvider) as HttpApiClient;
      expect(devClient.baseUrl, resolveApiBaseUrl(flavor: AppFlavor.dev));

      final prodContainer = ProviderContainer(
        overrides: [appFlavorProvider.overrideWithValue(AppFlavor.prod)],
      );
      addTearDown(prodContainer.dispose);
      final prodClient =
          prodContainer.read(apiClientProvider) as HttpApiClient;
      expect(prodClient.baseUrl, productionApiBaseUrl);
    });
  });

  group('production configuration guard', () {
    test('dev falls back to local storage when Firebase and REST are off', () {
      expect(
        resolveSchoolDataSourceKind(
          useFirebase: false,
          useRest: false,
          flavor: AppFlavor.dev,
        ),
        SchoolDataSourceKind.local,
      );
    });

    test('prod throws StateError instead of falling back to local storage', () {
      expect(
        () => resolveSchoolDataSourceKind(
          useFirebase: false,
          useRest: false,
          flavor: AppFlavor.prod,
        ),
        throwsStateError,
      );

      final container = ProviderContainer(
        overrides: [
          appFlavorProvider.overrideWithValue(AppFlavor.prod),
          useFirebaseProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);
      expect(
        () => container.read(schoolDataSourceProvider),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains(
              'Production flavour requires Firebase or REST',
            ),
          ),
        ),
      );
    });

    test('prod selects firebase or restApi when configured', () {
      expect(
        resolveSchoolDataSourceKind(
          useFirebase: true,
          useRest: false,
          flavor: AppFlavor.prod,
        ),
        SchoolDataSourceKind.firebase,
      );
      expect(
        resolveSchoolDataSourceKind(
          useFirebase: false,
          useRest: true,
          flavor: AppFlavor.prod,
        ),
        SchoolDataSourceKind.restApi,
      );
    });
  });
}
