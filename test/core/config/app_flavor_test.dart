import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parentlink/core/config/app_flavor.dart';
import 'package:parentlink/core/network/api_client.dart';
import 'package:parentlink/core/network/network_providers.dart';
import 'package:parentlink/features/auth/presentation/auth_controller.dart';
import 'package:parentlink/features/school_data/presentation/school_data_provider.dart';

void main() {
  group('resolveAppFlavor', () {
    test('defaults to development when unspecified or empty', () {
      expect(resolveAppFlavor(flavorName: ''), AppFlavor.development);
      expect(resolveAppFlavor(), AppFlavor.development);
    });

    test('parses development and production case-insensitively', () {
      expect(
        resolveAppFlavor(flavorName: 'development'),
        AppFlavor.development,
      );
      expect(
        resolveAppFlavor(flavorName: 'DEVELOPMENT'),
        AppFlavor.development,
      );
      expect(
        resolveAppFlavor(flavorName: 'production'),
        AppFlavor.production,
      );
      expect(
        resolveAppFlavor(flavorName: 'PRODUCTION'),
        AppFlavor.production,
      );
    });

    test('throws ArgumentError on unknown flavour', () {
      expect(() => resolveAppFlavor(flavorName: 'staging'), throwsArgumentError);
      expect(() => resolveAppFlavor(flavorName: 'dev'), throwsArgumentError);
      expect(() => resolveAppFlavor(flavorName: 'prod'), throwsArgumentError);
    });
  });

  group('endpoint and emulator selection by flavour', () {
    test('development flavour enables emulators and selects local test server', () {
      expect(AppFlavor.development.useEmulators, isTrue);
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.development, isAndroid: true),
        'http://10.0.2.2:3000',
      );
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.development, isAndroid: false),
        'http://127.0.0.1:3000',
      );
    });

    test('production flavour disables emulators and has no hardcoded URL', () {
      expect(AppFlavor.production.useEmulators, isFalse);
      expect(productionApiBaseUrl, isEmpty);
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.production, isAndroid: true),
        isEmpty,
      );
      expect(
        resolveApiBaseUrl(flavor: AppFlavor.production, isAndroid: false),
        isEmpty,
      );
    });

    test('explicit API_BASE_URL override wins for any flavour', () {
      expect(
        resolveApiBaseUrl(
          flavor: AppFlavor.production,
          overrideUrl: 'https://custom.example.com',
        ),
        'https://custom.example.com',
      );
    });

    test('apiClientProvider uses flavour-selected base URL', () {
      final devContainer = ProviderContainer(
        overrides: [appFlavorProvider.overrideWithValue(AppFlavor.development)],
      );
      addTearDown(devContainer.dispose);
      final devClient = devContainer.read(apiClientProvider) as HttpApiClient;
      expect(devClient.baseUrl, resolveApiBaseUrl(flavor: AppFlavor.development));

      final prodContainer = ProviderContainer(
        overrides: [appFlavorProvider.overrideWithValue(AppFlavor.production)],
      );
      addTearDown(prodContainer.dispose);
      final prodClient =
          prodContainer.read(apiClientProvider) as HttpApiClient;
      expect(prodClient.baseUrl, productionApiBaseUrl);
    });
  });

  group('production configuration guard', () {
    test(
      'development falls back to local storage when Firebase and REST are off',
      () {
        expect(
          resolveSchoolDataSourceKind(
            useFirebase: false,
            useRest: false,
            flavor: AppFlavor.development,
          ),
          SchoolDataSourceKind.local,
        );
      },
    );

    test(
      'production throws StateError instead of falling back to local storage',
      () {
        expect(
          () => resolveSchoolDataSourceKind(
            useFirebase: false,
            useRest: false,
            flavor: AppFlavor.production,
          ),
          throwsStateError,
        );

        final container = ProviderContainer(
          overrides: [
            appFlavorProvider.overrideWithValue(AppFlavor.production),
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
      },
    );

    test('production throws StateError when REST is enabled without API_BASE_URL', () {
      expect(
        () => resolveSchoolDataSourceKind(
          useFirebase: false,
          useRest: true,
          flavor: AppFlavor.production,
          restBaseUrl: '',
        ),
        throwsStateError,
      );
    });

    test('production selects firebase or restApi when configured', () {
      expect(
        resolveSchoolDataSourceKind(
          useFirebase: true,
          useRest: false,
          flavor: AppFlavor.production,
        ),
        SchoolDataSourceKind.firebase,
      );
      expect(
        resolveSchoolDataSourceKind(
          useFirebase: false,
          useRest: true,
          flavor: AppFlavor.production,
          restBaseUrl: 'https://school.example.com',
        ),
        SchoolDataSourceKind.restApi,
      );
    });
  });
}
