import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';

/// Pushes a route using [CupertinoPageRoute] in Liquid Glass mode,
/// [MaterialPageRoute] in Material 3 mode, or a fluid fade + scale/slide morph
/// in Material 3 × Liquid Glass Fusion mode.
Future<T?> pushAdaptivePage<T>(BuildContext context, WidgetBuilder builder) {
  final style = resolvedUiStyleOf(context);
  final Route<T> route = switch (style) {
    ResolvedUiStyle.liquidGlass => CupertinoPageRoute<T>(builder: builder),
    ResolvedUiStyle.material3 => MaterialPageRoute<T>(builder: builder),
    ResolvedUiStyle.materialLiquidFusion => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (pageContext, _, _) => builder(pageContext),
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final slide = Tween<Offset>(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
        ).animate(curved);
        final scale = Tween<double>(begin: 0.97, end: 1.0).animate(curved);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: slide,
            child: ScaleTransition(scale: scale, child: child),
          ),
        );
      },
    ),
  };
  return Navigator.of(context).push<T>(route);
}
