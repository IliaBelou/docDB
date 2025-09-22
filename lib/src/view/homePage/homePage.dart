import 'dart:developer';

import 'package:docdb/src/bloc/login/login_bloc.dart';
import 'package:docdb/src/global.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/view/inOutDocPage/InOutDocPage.dart';
import '/src/view/documentsPage/DocumentsPage.dart';
import '/src/view/eventsPage/EventsPage.dart';
import '/src/view/employeePage/employeePage.dart';

class MyHomePage extends StatefulWidget {
  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => MyHomePage(title: 'заголовок'));
  }

  final String title;

  MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class LogOut extends StatelessWidget {
  const LogOut({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<LoginBloc>().add(const LoginOut());
    return const Text('выход');
  }
}

class _MyHomePageState extends State<MyHomePage> {
  int selected = 0;
  bool isVisible = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          NavigationRail(
            leading: const SizedBox(height: 32.0),
            selectedIndex: selected,
            onDestinationSelected: (value) => onTapped(value),
            backgroundColor: Colors.blueGrey,
            extended: false, // Можно установить true для расширенной версии с текстом
            labelType: NavigationRailLabelType.all, // Показывать текст под иконками
            selectedIconTheme: const IconThemeData(color: Colors.white),
            unselectedIconTheme: const IconThemeData(color: Colors.grey),
            selectedLabelTextStyle: const TextStyle(color: Colors.white),
            unselectedLabelTextStyle: const TextStyle(color: Colors.grey),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.folder),
                label: Text('Документы'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.event),
                label: Text('События'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.logout),
                label: Text('Выход'),
              ),
            ],
          ),
          Expanded(
            child: AnimatedOpacity(
              opacity: isVisible ? 1 : 0,
              duration: const Duration(milliseconds: 400),
              child: Container(
                margin: const EdgeInsets.all(8),
                child: _buildContent(selected),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void onTapped(int value) {
    setState(() {
      isVisible = false;
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      setState(() {
        selected = value;
      });
    }).then((value) {
      setState(() {
        isVisible = true;
      });
    });
  }

  Widget _buildContent(int index) {
    Widget content;
    switch (index) {
      case 0:
        content = const DocumentsPage();
        break;
      case 1:
        content = const EventsPage();
        break;
      case 2:
        content = const LogOut();
        break;
      default:
        content = const SizedBox.shrink();
    }
    return SizedBox(
      width: double.infinity,
      child: content,
    );
  }
}