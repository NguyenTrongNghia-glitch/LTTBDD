import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Vẽ mã QR trên nền trắng rồi lưu vào thư viện ảnh của điện thoại.
Future<void> saveQrImage(BuildContext context, String data, String name) async {
  final messenger = ScaffoldMessenger.of(context);
  var message = 'Đã lưu ảnh QR vào thư viện';
  try {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawColor(Colors.white, BlendMode.src);
    canvas.translate(40, 40);
    QrPainter(data: data, version: QrVersions.auto, gapless: true)
        .paint(canvas, const Size(520, 520));
    final image = await recorder.endRecording().toImage(600, 600);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Gal.putImageBytes(bytes!.buffer.asUint8List(), name: name);
  } catch (_) {
    message = 'Không lưu được ảnh, hãy kiểm tra quyền truy cập';
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}
