import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/contact.dart';
import '../services/qr_parser.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ScanQrScreen extends StatefulWidget {
  final VoidCallback onSaved;
  const ScanQrScreen({super.key, required this.onSaved});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  bool _camera = false, _busy = false;

  Future<void> _handle(String? raw) async {
    if (_busy || !mounted) return;
    _busy = true; // camera gọi liên tục, chỉ xử lý một lần
    setState(() => _camera = false);
    final Contact? c = raw == null ? null : parseQr(raw);
    if (c == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không đọc được mã QR JSON/vCard')));
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Lưu vào danh bạ?'),
          content: Text(
              '${c.name}\nMSSV: ${c.mssv}\nLớp: ${c.className}\n${c.phone}\n${c.email}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Lưu')),
          ],
        ),
      );
      if (ok == true) {
        await StorageService().add(c);
        if (mounted) widget.onSaved();
      }
    }
    _busy = false;
  }

  Future<void> _fromImage() async {
    setState(() => _camera = false);
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img == null) return;
    final controller = MobileScannerController(autoStart: false);
    String? raw;
    try {
      final result = await controller.analyzeImage(img.path);
      if (result != null && result.barcodes.isNotEmpty) {
        raw = result.barcodes.first.rawValue;
      }
    } catch (_) {
      raw = null;
    } finally {
      await controller.dispose();
    }
    await _handle(raw);
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(color: gold, width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: _camera
                  ? MobileScanner(onDetect: (capture) {
                      if (capture.barcodes.isNotEmpty) {
                        _handle(capture.barcodes.first.rawValue);
                      }
                    })
                  : const Icon(Icons.qr_code_2, size: 120, color: gold),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => setState(() => _camera = !_camera),
            icon: const Icon(Icons.camera_alt),
            label: Text(_camera ? 'Tắt camera' : 'Bật camera quét QR'),
          ),
          OutlinedButton.icon(
              onPressed: _fromImage,
              icon: const Icon(Icons.image),
              label: const Text('Chọn ảnh QR')),
          // Dùng để demo trên máy ảo, có thể xóa trước khi nộp
          TextButton(
            onPressed: () => _handle(
                '{"name":"Phạm Thảo Vy","mssv":"0024410512","className":"ĐHCNTT24A",'
                '"phone":"0909887766","email":"vy.pt24@sinhvien.edu.vn"}'),
            child: const Text('Mô phỏng quét'),
          ),
        ],
      );
}
