import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'app/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final boot = await bootstrapApp();

  runApp(
    ProviderScope(
      overrides: [
        coreDatabaseProvider.overrideWithValue(boot.coreDatabase),
        moduleDbFactoryProvider.overrideWithValue(boot.dbFactory),
        moduleRegistryProvider.overrideWithValue(boot.moduleRegistry),
        initialLocalePreferenceProvider.overrideWithValue(
          boot.initialLocalePreference,
        ),
      ],
      child: const DigitalArchiveApp(),
    ),
  );
}
