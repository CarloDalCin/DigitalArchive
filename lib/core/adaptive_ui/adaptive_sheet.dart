import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_platform.dart';
import 'glass_surface.dart';

/// Displays a style-adaptive modal bottom sheet using centralized
/// [GlassSurface] (`radius 28`, `blur 18`) in Liquid Glass and Fusion modes.
Future<T?> showAdaptiveModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = true,
}) {
  final style = resolvedUiStyleOf(context);
  if (style == ResolvedUiStyle.liquidGlass) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
        final maxHeight = MediaQuery.sizeOf(sheetContext).height *
            (isScrollControlled ? 0.92 : 0.6);

        return Padding(
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: GlassSurface(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              blurSigma: GlassSurface.defaultBlurSigma,
              enableBlur: true,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 10, bottom: 10),
                        width: 38,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    if (title != null) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: (theme.textTheme.titleMedium ?? const TextStyle())
                              .copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      Container(
                        height: 0.5,
                        color: scheme.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ],
                    Flexible(child: builder(sheetContext)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  if (style == ResolvedUiStyle.materialLiquidFusion) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
        return Padding(
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: GlassSurface(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            blurSigma: GlassSurface.defaultBlurSigma,
            enableBlur: true,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 10),
                      width: 40,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  Flexible(child: builder(sheetContext)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: title == null
            ? builder(sheetContext)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Text(
                      title,
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                  ),
                  Flexible(child: builder(sheetContext)),
                ],
              ),
      );
    },
  );
}
