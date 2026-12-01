import 'dart:typed_data';

import 'package:flutter/services.dart';

/// يحفظ صورة PNG في معرض الهاتف عبر كود أندرويد الأصلي (MediaStore).
class MediaSaver {
  static const _channel = MethodChannel('apk_reader');

  static Future<void> savePng(Uint8List bytes, String name) async {
    await _channel.invokeMethod<String>('saveImage', {'bytes': bytes, 'name': name});
  }
}
