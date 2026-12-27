import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/collection_item.dart';
import '../preferences/app_preferences.dart';
import '../storage/preview_image_cache_service.dart';
import 'adaptive_platform.dart';

/// Displays an item's official reference preview thumbnail (asset or cached
/// remote URL respecting [PreviewDownloadPolicy]) with a crisp platform-native
/// placeholder when offline or unavailable.
class ReferencePreviewImage extends StatefulWidget {
  const ReferencePreviewImage({
    super.key,
    required this.moduleId,
    required this.media,
    required this.cacheService,
    required this.policy,
    this.size = 44,
    this.circular = true,
    this.placeholderLabel,
    this.fallbackIcon = Icons.collections_outlined,
    this.fallbackCupertinoIcon = CupertinoIcons.collections,
  });

  final String moduleId;
  final ItemReferenceMedia media;
  final PreviewImageCacheService cacheService;
  final PreviewDownloadPolicy policy;
  final double size;
  final bool circular;
  final String? placeholderLabel;
  final IconData fallbackIcon;
  final IconData fallbackCupertinoIcon;

  @override
  State<ReferencePreviewImage> createState() => _ReferencePreviewImageState();
}

class _ReferencePreviewImageState extends State<ReferencePreviewImage> {
  File? _cachedFile;
  String? _loadedKey;

  @override
  void initState() {
    super.initState();
    _resolvePreview();
  }

  @override
  void didUpdateWidget(covariant ReferencePreviewImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.media.obverseUrl != widget.media.obverseUrl ||
        oldWidget.policy != widget.policy ||
        oldWidget.moduleId != widget.moduleId) {
      _resolvePreview();
    }
  }

  Future<void> _resolvePreview() async {
    final url = widget.media.obverseUrl;
    if (url == null || url.trim().isEmpty) {
      if (_cachedFile != null && mounted) {
        setState(() {
          _cachedFile = null;
          _loadedKey = null;
        });
      }
      return;
    }

    final requestKey = '${widget.moduleId}|$url|${widget.policy.storageValue}';
    if (_loadedKey == requestKey) return;
    _loadedKey = requestKey;

    final file = await widget.cacheService.getOrFetchPreview(
      moduleId: widget.moduleId,
      url: url,
      policy: widget.policy,
    );
    if (!mounted || _loadedKey != requestKey) return;
    setState(() => _cachedFile = file);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final radius = BorderRadius.circular(widget.circular ? size / 2 : 12);

    Widget content;
    final asset = widget.media.obverseAsset;
    if (asset != null && asset.isNotEmpty) {
      content = Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildPlaceholder(context),
      );
    } else if (_cachedFile != null) {
      content = Image.file(
        _cachedFile!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildPlaceholder(context),
      );
    } else {
      content = _buildPlaceholder(context);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: adaptiveSeparatorColor(context),
          width: 0.6,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final primary = adaptivePrimaryColor(context);
    final label = widget.placeholderLabel;

    return ColoredBox(
      color: primary.withValues(alpha: 0.10),
      child: Center(
        child: label != null && label.isNotEmpty && widget.size >= 40
            ? Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: widget.size >= 72 ? 18 : 11,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              )
            : Icon(
                isCupertino(context)
                    ? widget.fallbackCupertinoIcon
                    : widget.fallbackIcon,
                size: widget.size * 0.48,
                color: primary.withValues(alpha: 0.72),
              ),
      ),
    );
  }
}
