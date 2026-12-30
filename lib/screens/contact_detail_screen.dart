import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/contact.dart';
import '../services/qr_image.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ContactDetailScreen extends StatelessWidget {
  final Contact contact;
  const ContactDetailScreen({super.key, required this.contact});

  Future<void> _open(BuildContext context, String scheme, String path) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri(scheme: scheme, path: path));
    } catch (_) {}
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Máy không có ứng dụng phù hợp')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = contact;
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết liên hệ')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Hero(
              tag: c.id,
              child: CircleAvatar(
                radius: 44,
                backgroundColor: gold,
                foregroundColor: navy,
                child: Text(initials(c.name), style: const TextStyle(fontSize: 26)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${c.name}\n${c.mssv}  ${c.className}\n${c.phone}\n${c.email}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              color: Colors.white,
              child: QrImageView(data: c.toQrText(), size: 180),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
              onPressed: () =>
                  saveQrImage(context, c.toQrText(), 'QR_${c.mssv}'),
              icon: const Icon(Icons.download),
              label: const Text('Tải ảnh QR')),
          FilledButton.icon(
              onPressed: c.phone.isEmpty ? null : () => _open(context, 'tel', c.phone),
              icon: const Icon(Icons.call),
              label: const Text('Gọi điện')),
          OutlinedButton.icon(
              onPressed: c.email.isEmpty ? null : () => _open(context, 'mailto', c.email),
              icon: const Icon(Icons.email),
              label: const Text('Gửi email')),
          TextButton(
            onPressed: () async {
              await StorageService().remove(c.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Xóa liên hệ', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
