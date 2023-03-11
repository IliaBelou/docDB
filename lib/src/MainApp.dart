import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:docdb/src/theme.dart';
import 'presentation/loginPage/loginPage.dart';


class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}










