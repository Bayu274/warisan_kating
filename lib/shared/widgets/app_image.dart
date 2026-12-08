import 'dart:typed_data';

import 'package:flutter/material.dart';

final Map<String, Uint8List> _dataUriCache = {};
const int _maxDataUriCache = 60;

Uint8List? _decodeDataUri(String url) {
  if (!url.startsWith('data:')) return null;
  final cached = _dataUriCache.remove(url);
  if (cached != null) {
    _dataUriCache[url] = cached;
    return cached;
  }
  try {
    final bytes = UriData.parse(url).contentAsBytes();
    _dataUriCache[url] = bytes;
    while (_dataUriCache.length > _maxDataUriCache) {
      _dataUriCache.remove(_dataUriCache.keys.first);
    }
    return bytes;
  } catch (_) {
    return null;
  }
}

/// Returns a [MemoryImage] for `data:` URIs or a [NetworkImage] otherwise.
ImageProvider appImageProvider(String url) {
  final bytes = _decodeDataUri(url);
  if (bytes != null) return MemoryImage(bytes);
  return NetworkImage(url);
}

/// Renders either an inline `data:` image or a network image with loading/error states.
class AppImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final Widget placeholder;

  const AppImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) return placeholder;

    final bytes = _decodeDataUri(url);
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: progress.expectedTotalBytes != null
                ? progress.cumulativeBytesLoaded /
                    progress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
