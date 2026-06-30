import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

class FirestoreImageDisplayService {
  static Widget displayImageFromBase64(
    String? base64String, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? errorWidget,
  }) {
    if (base64String == null || base64String.isEmpty) {
      return errorWidget ?? const SizedBox.shrink();
    }

    try {
      Uint8List bytes = base64Decode(base64String);
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return errorWidget ?? const SizedBox.shrink();
        },
      );
    } catch (_) {
      return errorWidget ?? const SizedBox.shrink();
    }
  }
}
