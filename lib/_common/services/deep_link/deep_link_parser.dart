part of '../../common.dart';

/// Generic deep-link match result for [DeepLinkService].
final class DeepLinkMatch {
  final Uri uri;
  final String? id;

  const DeepLinkMatch({required this.uri, this.id});
}

/// Configurable parser: custom scheme and/or https host + path prefix.
final class DeepLinkParser {
  final String? customScheme;
  final String? httpsHost;
  final String pathPrefix;

  const DeepLinkParser({
    this.customScheme,
    this.httpsHost,
    this.pathPrefix = '/',
  });

  bool isSupported(Uri uri) {
    if (customScheme != null && uri.scheme == customScheme) {
      return uri.path.startsWith(pathPrefix) || pathPrefix == '/';
    }
    if (httpsHost != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host == httpsHost) {
      return uri.path.startsWith(pathPrefix);
    }
    return false;
  }

  /// Extracts a trailing path segment after [pathPrefix] as [DeepLinkMatch.id].
  DeepLinkMatch? parse(Uri uri) {
    if (!isSupported(uri)) return null;

    final path = uri.path;
    String? id;
    if (pathPrefix.isNotEmpty && path.startsWith(pathPrefix)) {
      final rest = path.substring(pathPrefix.length).replaceFirst(RegExp(r'^/'), '');
      if (rest.isNotEmpty) {
        id = rest.split('/').first;
      }
    }

    return DeepLinkMatch(uri: uri, id: id);
  }
}
