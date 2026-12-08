import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/errors/app_exception.dart';

/// Captures, saves and shares rendered cards.
abstract final class CardExport {
  /// Captures the card at roughly 1080 px wide.
  static Future<Uint8List> capture(ScreenshotController controller, BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final width = box?.size.width ?? 360;
    final ratio = (1080 / width).clamp(2.0, 4.0);
    final bytes = await controller.capture(pixelRatio: ratio);
    if (bytes == null) throw const AppException('تعذّر تجهيز صورة البطاقة.');
    return bytes;
  }

  static Future<void> saveToGallery(Uint8List bytes) async {
    try {
      await Gal.putImageBytes(bytes, album: 'ديوانك', name: 'diwenek_${DateTime.now().millisecondsSinceEpoch}');
    } on GalException catch (e) {
      if (e.type == GalExceptionType.permissionDenied) {
        throw const AppException('يرجى السماح لديوانك بحفظ الصور من إعدادات الجهاز.');
      }
      throw const AppException('تعذّر حفظ الصورة في المعرض.');
    }
  }

  static Future<void> share(Uint8List bytes, {Rect? origin}) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/diwenek_card_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'image/png')],
      text: 'صُمّمت هذه البطاقة بتطبيق #ديوانك ✨',
      sharePositionOrigin: origin,
    ));
  }
}
