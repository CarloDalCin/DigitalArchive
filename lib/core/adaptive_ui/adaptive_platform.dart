import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Returns `true` when the active platform should render Cupertino (iOS/macOS)
/// widgets and conventions.
///
/// Uses `Theme.of(context).platform`, which respects `defaultTargetPlatform`,
/// `debugDefaultTargetPlatformOverride`, and explicit `ThemeData(platform: ...)`
/// overrides in widget tests.
bool isCupertino(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

/// Primary elevated/card surface color adapted for the active platform.
Color adaptiveSurfaceColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);
  }
  return Theme.of(context).colorScheme.surfaceContainerLow;
}

/// Grouped screen background color adapted for the active platform.
Color adaptiveGroupedBackgroundColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoColors.systemGroupedBackground.resolveFrom(context);
  }
  return Theme.of(context).colorScheme.surface;
}

/// Primary accent/action color adapted for the active platform.
Color adaptivePrimaryColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoDynamicColor.resolve(
      CupertinoTheme.of(context).primaryColor,
      context,
    );
  }
  return Theme.of(context).colorScheme.primary;
}

/// Secondary label/subtitle text color adapted for the active platform.
Color adaptiveSecondaryTextColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoColors.secondaryLabel.resolveFrom(context);
  }
  return Theme.of(context).colorScheme.onSurfaceVariant;
}

/// Hairline separator/divider color adapted for the active platform.
Color adaptiveSeparatorColor(BuildContext context) {
  if (isCupertino(context)) {
    return CupertinoColors.separator.resolveFrom(context);
  }
  return Theme.of(context).colorScheme.outlineVariant;
}

/// Shows a brief, non-blocking feedback message.
///
/// On Material platforms this uses [ScaffoldMessenger.showSnackBar] (falling
/// back to an overlay toast pill if no [ScaffoldMessenger] is present). On
/// Cupertino platforms this renders a pure non-blocking [OverlayEntry] pill so
/// it never depends on `ScaffoldMessenger` or `Material`.
void showAdaptiveFeedbackBanner(BuildContext context, String message) {
  if (!isCupertino(context)) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
  }

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    return;
  }

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => _AdaptiveToastPill(
      message: message,
      onComplete: () {
        if (entry.mounted) {
          entry.remove();
        }
      },
    ),
  );
  overlay.insert(entry);
}

class _AdaptiveToastPill extends StatefulWidget {
  const _AdaptiveToastPill({
    required this.message,
    required this.onComplete,
  });

  final String message;
  final VoidCallback onComplete;

  @override
  State<_AdaptiveToastPill> createState() => _AdaptiveToastPillState();
}

class _AdaptiveToastPillState extends State<_AdaptiveToastPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 75,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 15,
      ),
    ]).animate(_controller);
    _controller.addStatusListener(_handleStatusChanged);
    _controller.forward();
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaPadding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final viewInsets = MediaQuery.maybeViewInsetsOf(context) ?? EdgeInsets.zero;
    final brightness = CupertinoTheme.brightnessOf(context);
    final backgroundColor = brightness == Brightness.dark
        ? CupertinoColors.secondarySystemBackground
            .resolveFrom(context)
            .withValues(alpha: 0.94)
        : const Color(0xE61C1C1E);
    final textStyle = CupertinoTheme.of(context).textTheme.textStyle.copyWith(
          color: CupertinoColors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.none,
        );

    return Positioned(
      left: 24,
      right: 24,
      bottom: viewInsets.bottom + mediaPadding.bottom + 24,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _opacity,
          child: Center(
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: CupertinoColors.white.withValues(alpha: 0.12),
                    width: 0.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.black.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  widget.message,
                  style: textStyle,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
