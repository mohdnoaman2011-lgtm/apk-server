import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Text;
import 'package:qr_flutter/qr_flutter.dart';

/// يرسم رمز QR كصورة PNG نظيفة: خلفية بيضاء وهامش واضح واسم التطبيق أسفله.
Future<Uint8List> renderQrPng(String data, String title) async {
  const double w = 1024;
  const double margin = 96;
  const double qr = w - margin * 2;
  const double footer = 170;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, w, w + footer), Paint()..color = Colors.white);

  final painter = QrPainter(
    data: data,
    version: QrVersions.auto,
    gapless: true,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
  );
  canvas.save();
  canvas.translate(margin, margin);
  painter.paint(canvas, const Size(qr, qr));
  canvas.restore();

  final tp = TextPainter(
    text: TextSpan(
      text: title,
      style: const TextStyle(color: Colors.black, fontSize: 64, fontWeight: FontWeight.w700),
    ),
    textDirection: ui.TextDirection.rtl,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: w - margin * 2);
  tp.paint(canvas, Offset((w - tp.width) / 2, w - 30));

  final image = await recorder.endRecording().toImage(w.toInt(), (w + footer).toInt());
  final data2 = await image.toByteData(format: ui.ImageByteFormat.png);
  return data2!.buffer.asUint8List();
}
