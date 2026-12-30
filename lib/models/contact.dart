class Contact {
  final String name, mssv, className, phone, email;

  const Contact({
    required this.name,
    this.mssv = '',
    this.className = '',
    this.phone = '',
    this.email = '',
  });

  // Dùng để chống lưu trùng và làm tag cho Hero
  String get id => mssv.isNotEmpty ? mssv : '$name|$phone';

  // Nội dung mã QR: chữ thường, máy quét nào cũng đọc được
  String toQrText() => [
        name,
        'Công nghệ Thông tin, $className',
        'MSSV: $mssv',
        'SĐT: $phone',
        'Email: $email',
      ].join('\n');

  Map<String, dynamic> toJson() => {
        'name': name,
        'mssv': mssv,
        'className': className,
        'phone': phone,
        'email': email,
      };

  factory Contact.fromJson(Map<String, dynamic> j) {
    String get(String k) => (j[k] ?? '').toString().trim();
    return Contact(
      name: get('name'),
      mssv: get('mssv'),
      className: get('className'),
      phone: get('phone'),
      email: get('email'),
    );
  }
}
