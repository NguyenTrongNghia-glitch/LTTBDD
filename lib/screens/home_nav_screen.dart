import 'package:flutter/material.dart';
import 'contacts_screen.dart';
import 'my_card_screen.dart';
import 'scan_qr_screen.dart';

class HomeNavScreen extends StatefulWidget {
  const HomeNavScreen({super.key});

  @override
  State<HomeNavScreen> createState() => _HomeNavScreenState();
}

class _HomeNavScreenState extends State<HomeNavScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    const titles = ['Thẻ của tôi', 'Quét QR', 'Danh bạ'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_tab])),
      // Chỉ dựng tab đang mở, nhờ vậy camera tự tắt khi chuyển tab
      body: [
        const MyCardScreen(),
        ScanQrScreen(onSaved: () => setState(() => _tab = 2)),
        const ContactsScreen(),
      ][_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        backgroundColor: const Color(0xFF0B1120),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.badge), label: 'Thẻ của tôi'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Quét QR'),
          BottomNavigationBarItem(icon: Icon(Icons.contacts), label: 'Danh bạ'),
        ],
      ),
    );
  }
}
