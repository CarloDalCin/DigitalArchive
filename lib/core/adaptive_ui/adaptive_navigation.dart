import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive_platform.dart';

/// Pushes a route using [CupertinoPageRoute] on iOS/macOS and
/// [MaterialPageRoute] on Material platforms.
Future<T?> pushAdaptivePage<T>(BuildContext context, WidgetBuilder builder) {
  final route = isCupertino(context)
      ? CupertinoPageRoute<T>(builder: builder)
      : MaterialPageRoute<T>(builder: builder);
  return Navigator.of(context).push<T>(route);
}
