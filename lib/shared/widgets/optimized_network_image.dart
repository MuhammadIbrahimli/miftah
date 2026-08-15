import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Сетевое изображение с дисковым кэшем и декодированием под размер экрана.
class OptimizedNetworkImage extends StatelessWidget {
  /// Создаёт изображение, визуально совместимое с [Image.network].
  const OptimizedNetworkImage({
    required this.url,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
    this.cacheLogicalWidth,
    this.placeholderBuilder,
    this.errorBuilder,
    super.key,
  });

  /// URL исходного изображения.
  final String url;

  /// Отображаемая ширина.
  final double? width;

  /// Отображаемая высота.
  final double? height;

  /// Масштабирование изображения.
  final BoxFit? fit;

  /// Выравнивание изображения.
  final Alignment alignment;

  /// Максимальная логическая ширина decode/cache.
  final double? cacheLogicalWidth;

  /// Placeholder на время чтения сети или дискового кэша.
  final WidgetBuilder? placeholderBuilder;

  /// Fallback при сетевой ошибке.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logicalWidth =
        cacheLogicalWidth ??
        ((width != null && width!.isFinite) ? width! : screenWidth);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (logicalWidth * pixelRatio).ceil().clamp(1, 4096);

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      memCacheWidth: cacheWidth,
      maxWidthDiskCache: cacheWidth,
      placeholder: placeholderBuilder == null
          ? null
          : (context, _) => placeholderBuilder!(context),
      errorWidget: (context, _, error) =>
          errorBuilder?.call(context, error) ?? const SizedBox.shrink(),
    );
  }
}
