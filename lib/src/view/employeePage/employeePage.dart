
import 'package:flutter/material.dart';

class EmployersPage extends StatefulWidget {
  const EmployersPage({super.key});

  @override
  _EmployersPageState createState() => _EmployersPageState();
}

class _EmployersPageState extends State<EmployersPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Сотрудники'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blueGrey,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
      ),
      body: const Center(
        child: Text('Сотрудники'),
      ),
    );
  }
}