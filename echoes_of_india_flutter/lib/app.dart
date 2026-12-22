import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/home_shell.dart';

class EchoesApp extends StatelessWidget {
  const EchoesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Echoes of India',
      debugShowCheckedModeBanner: false,
      theme: EchoTheme.light(),
      home: const HomeShell(),
    );
  }
}
