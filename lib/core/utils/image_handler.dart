import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';

class ImageHandler {
  static String getDisplayUrl(String? path) {
    if (path == null || path.isEmpty) return "https://via.placeholder.com/150";
    if (path.startsWith('http')) return path;

    String cleanPath = path.startsWith('/') ? path.substring(1) : path;

    if (!cleanPath.startsWith('storage/')) {
      cleanPath = 'storage/$cleanPath';
    }

    String finalUrl = "${ApiConstants.domain}/$cleanPath";

    if (kIsWeb) {
      return "https://images1-focus-opensocial.googleusercontent.com/gadgets/proxy?container=focus&refresh=2592000&url=${Uri.encodeComponent(finalUrl)}";
    }

    return finalUrl;
  }
}
