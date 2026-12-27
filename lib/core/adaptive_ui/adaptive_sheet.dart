import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ui_style_controller.dart';
import 'adaptive_list_tile.dart';
import 'adaptive_platform.dart';
import 'glass_surface.dart';
import 'native_ios/native_ios_bridge.dart';

/// Describes a selectable row in [showAdaptiveActionSheet].
class AdaptiveSheetAction<T> {
  const AdaptiveSheetAction({
    required this.id,
    required this.value,
    required this.title,
    this.subtitle,
    this.sfSymbol,
    this.icon,
    this.cupertinoIcon,
    this.isSelected = false,
    this.isDestructive = false,
  });

  final String id;
  final T value;
  final String title;
  final String? subtitle;
  final String? sfSymbol;
  final IconData? icon;
  final IconData? cupertinoIcon;
  final bool isSelected;
  final bool isDestructive;
}

/// Presents a native SwiftUI/UIKit sheet on iOS when [RenderStyle.native] and
/// [NativeIosBridge] are active, otherwise falling back seamlessly to
/// [showAdaptiveModalSheet] with `GlassSurface` styling.
Future<T?> showAdaptiveActionSheet<T>({
  required BuildContext context,
  String? title,
  String? message,
  String? cancelLabel,
  List<String> detents = const ['medium', 'large'],
  required List<AdaptiveSheetAction<T>> actions,
  NativeIosBridge? bridge,
}) async {
  final style = resolvedUiStyleOf(context);
  final effectiveBridge = bridge ?? NativeIosBridge.instance;

  if (style == ResolvedUiStyle.liquidGlass) {
    final supported = await effectiveBridge.probeSupport();
    if (supported && context.mounted) {
      final res = await effectiveBridge.tryShowNativeIosSheet(
        title: title,
        message: message,
        detents: detents,
        brightness: Theme.of(context).brightness,
        cancelLabel: cancelLabel,
        actions: [
          for (final action in actions)
            NativeIosSheetAction(
              id: action.id,
              title: action.title,
              subtitle: action.subtitle,
              sfSymbol: action.sfSymbol,
              isSelected: action.isSelected,
              isDestructive: action.isDestructive,
            ),
        ],
      );
      if (res.handled) {
        if (res.selectedId == null) return null;
        for (final action in actions) {
          if (action.id == res.selectedId) {
            return action.value;
          }
        }
        return null;
      }
    }
  }

  if (!context.mounted) return null;
  return showAdaptiveModalSheet<T>(
    context: context,
    title: title,
    builder: (sheetContext) => ListView(
      shrinkWrap: true,
      children: [
        if (message != null && message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: adaptiveSecondaryTextColor(sheetContext),
              ),
            ),
          ),
        for (final action in actions)
          AdaptiveListTile(
            leading: (action.icon != null || action.cupertinoIcon != null)
                ? Icon(
                    isCupertino(sheetContext)
                        ? (action.cupertinoIcon ?? action.icon)
                        : action.icon,
                    color: action.isDestructive
                        ? adaptiveErrorColor(sheetContext)
                        : (action.isSelected
                              ? adaptivePrimaryColor(sheetContext)
                              : null),
                  )
                : null,
            title: Text(
              action.title,
              style: TextStyle(
                fontWeight:
                    action.isSelected ? FontWeight.w700 : FontWeight.w500,
                color: action.isDestructive
                    ? adaptiveErrorColor(sheetContext)
                    : null,
              ),
            ),
            subtitle: action.subtitle != null ? Text(action.subtitle!) : null,
            trailing: action.isSelected
                ? Icon(
                    isCupertino(sheetContext)
                        ? CupertinoIcons.check_mark
                        : Icons.check,
                    color: adaptivePrimaryColor(sheetContext),
                  )
                : null,
            onTap: () => Navigator.of(sheetContext).pop(action.value),
          ),
      ],
    ),
  );
}

/// Displays a style-adaptive modal bottom sheet using centralized
/// [GlassSurface] (`radius 28`, `blur 18`) in Liquid Glass and Fusion modes.
Future<T?> showAdaptiveModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = true,
}) {
  final style = resolvedUiStyleOf(context);
  final renderStyle = AdaptiveUiStyleScope.renderStyleOf(context);
  if (style == ResolvedUiStyle.liquidGlass) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
        final maxHeight = MediaQuery.sizeOf(sheetContext).height *
            (isScrollControlled ? 0.92 : 0.6);

        return AdaptiveUiStyleScope(
          style: style,
          renderStyle: renderStyle,
          child: Padding(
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
                      Flexible(
                        child: Builder(
                          builder: (innerContext) => builder(innerContext),
                        ),
                      ),
                    ],
                  ),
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
