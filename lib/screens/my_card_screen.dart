import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/qr_image.dart';
import '../services/storage_service.dart';
import '../widgets/flip_student_card.dart';

class MyCardScreen extends StatefulWidget {
  const MyCardScreen({super.key});

  @override
  State<MyCardScreen> createState() => _MyCardScreenState();
}

class _MyCardScreenState extends State<MyCardScreen> {
  Contact? _card;
  final _flipKey = GlobalKey<FlipStudentCardState>();

  @override
  void initState() {
    super.initState();
    StorageService().loadCard().then((c) {
      if (mounted) setState(() => _card = c);
    });
  }

  Future<void> _edit() async {
    final old = _card!.toJson();
    const labels = {
      'name': 'Họ và tên',
      'mssv': 'MSSV',
      'className': 'Lớp',
      'phone': 'Số điện thoại',
      'email': 'Email',
    };
    final values = Map<String, dynamic>.from(old);
    final form = GlobalKey<FormState>();
    final result = await showModalBottomSheet<Contact>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (final e in labels.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      initialValue: old[e.key],
                      decoration: InputDecoration(labelText: e.value),
                      onChanged: (v) => values[e.key] = v,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Vui lòng nhập ${e.value}' : null,
                    ),
                  ),
                FilledButton(
                  onPressed: () {
                    if (form.currentState!.validate()) {
                      Navigator.pop(ctx, Contact.fromJson(values));
                    }
                  },
                  child: const Text('Lưu và tạo QR'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null) return;
    await StorageService().saveCard(result);
    if (mounted) setState(() => _card = result);
  }

  @override
  Widget build(BuildContext context) {
    if (_card == null) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FlipStudentCard(key: _flipKey, card: _card!),
        const SizedBox(height: 16),
        FilledButton.icon(
            onPressed: () => _flipKey.currentState?.flip(),
            icon: const Icon(Icons.sync),
            label: const Text('Lật thẻ (Xem mặt trước / Mã QR)')),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Sửa thông tin')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => saveQrImage(
                      context, _card!.toQrText(), 'QR_${_card!.mssv}'),
                  icon: const Icon(Icons.download),
                  label: const Text('Tải ảnh QR')),
            ),
          ],
        ),
        const Card(
          margin: EdgeInsets.only(top: 12),
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Mẹo sử dụng nhanh:\n'
              '• Bấm vào thẻ hoặc nút Lật thẻ để xoay 180°.\n'
              '• Sau khi chỉnh sửa thông tin, mặt trước và mã QR tự cập nhật.',
              style: TextStyle(height: 1.6),
            ),
          ),
        ),
      ],
    );
  }
}
