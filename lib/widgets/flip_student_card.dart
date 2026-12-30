import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/contact.dart';
import '../theme/app_theme.dart';

class FlipStudentCard extends StatefulWidget {
  final Contact card;
  const FlipStudentCard({super.key, required this.card});

  @override
  State<FlipStudentCard> createState() => FlipStudentCardState();
}

class FlipStudentCardState extends State<FlipStudentCard> {
  bool _back = false;

  void flip() => setState(() => _back = !_back);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: flip,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _back ? pi : 0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          builder: (_, angle, __) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: angle <= pi / 2
                ? _face(_front())
                // Xoay ngược mặt sau để chữ không bị lật gương
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(pi),
                    child: _face(_qr()),
                  ),
          ),
        ),
      );

  Widget _face(Widget child) => Container(
        height: 380,
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [navy, surface, Color(0xFF0B1120)],
          ),
          border: Border.all(color: gold, width: 1.5),
          borderRadius: BorderRadius.circular(24),
        ),
        // Tự thu nhỏ nếu màn hình hẹp hoặc cỡ chữ hệ thống lớn
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: 290, height: 330, child: child),
        ),
      );

  Widget _front() {
    final c = widget.card;
    const dim = TextStyle(color: Colors.white60, fontSize: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ĐẠI HỌC ĐỒNG THÁP',
            style: TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const Text('Thẻ sinh viên số', style: dim),
        const Spacer(),
        Container(
          width: 46,
          height: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [goldLight, gold]),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const Spacer(),
        Text(c.name,
            maxLines: 2,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        Text('Công nghệ Thông tin, ${c.className}', style: const TextStyle(color: goldLight)),
        const Divider(height: 28, color: Color(0x55F59E0B)),
        const Text('MSSV', style: dim),
        Text(c.mssv,
            style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(c.phone),
        Text(c.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: dim),
      ],
    );
  }

  Widget _qr() => Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const Text('Mã QR định danh', style: TextStyle(color: gold, fontSize: 16)),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: goldLight, width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: QrImageView(data: widget.card.toQrText(), size: 220),
          ),
          Text('MSSV: ${widget.card.mssv}'),
        ],
      );
}
