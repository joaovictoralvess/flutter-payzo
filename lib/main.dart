import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

void main() {
  runApp(const PayzoApp());
}

class PayzoApp extends StatelessWidget {
  const PayzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
