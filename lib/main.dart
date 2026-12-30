import 'package:flutter/material.dart';
import 'screens/home_nav_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Thẻ sinh viên QR',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const HomeNavScreen(),
      );
}
