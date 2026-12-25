import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final boot = await bootstrapApp();

  runApp(
    ProviderScope(
      overrides: boot.overrides,
      child: const DigitalArchiveApp(),
    ),
  );
}
