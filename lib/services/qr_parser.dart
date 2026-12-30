import 'dart:convert';
import '../models/contact.dart';

/// Đọc nội dung QR dạng JSON hoặc vCard. Sai định dạng thì trả về null.
Contact? parseQr(String raw) {
  final text = raw.replaceFirst('\uFEFF', '').trim();
  if (text.toUpperCase().startsWith('BEGIN:VCARD')) {
    String field(String key) =>
        RegExp('^$key(?:;[^:\r\n]*)?:(.*)\$', multiLine: true, caseSensitive: false)
            .firstMatch(text)
            ?.group(1)
            ?.trim() ??
        '';
    final name = field('FN');
    if (name.isEmpty) return null;
    return Contact(
      name: name,
      mssv: field('X-MSSV'),
      className: field('X-LOP').isNotEmpty ? field('X-LOP') : field('ORG'),
      phone: field('TEL'),
      email: field('EMAIL'),
    );
  }
  final lines = text.split('\n').map((e) => e.trim()).toList();
  if (lines.length >= 3 && lines.any((e) => e.startsWith('MSSV:'))) {
    String value(String label) => lines
        .firstWhere((e) => e.startsWith(label), orElse: () => label)
        .substring(label.length)
        .trim();
    return Contact(
      name: lines[0],
      className: lines[1].split(', ').last,
      mssv: value('MSSV:'),
      phone: value('SĐT:'),
      email: value('Email:'),
    );
  }
  try {
    final data = jsonDecode(text);
    if (data is! Map<String, dynamic>) return null;
    final c = Contact.fromJson(data);
    return c.name.isEmpty ? null : c;
  } on FormatException {
    return null;
  }
}
