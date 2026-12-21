import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/school_data/data/local_school_repository.dart';
import 'features/school_data/presentation/school_data_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        schoolRepositoryProvider.overrideWith(
          (ref) => LocalSchoolRepository(store: FileSchoolDataStore()),
        ),
      ],
      child: const ParentLinkApp(),
    ),
  );
}
