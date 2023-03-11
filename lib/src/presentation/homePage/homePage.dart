
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:simple_sidebar/simple_sidebar.dart';
import 'package:simple_sidebar/simple_sidebar_item.dart';
import 'package:simple_sidebar/simple_sidebar_theme.dart';
import '/src/presentation/inOutDocPage/InOutDocPage.dart';
import '/src/presentation/documentsPage/DocumentsPage.dart';
import '/src/presentation/eventsPage/EventsPage.dart';
import '/src/presentation/employeePage/employeePage.dart';

class MyHomePage extends StatefulWidget {
  final List<SimpleSidebarItem> sidebarItems = [
    SimpleSidebarItem(
        title: "Входящие/Исходящие",
        iconFront: Icons.mail,
        child: const Center(child: InOutDocPage())),
    SimpleSidebarItem(
        title: "Документы",
        iconFront: Icons.folder,
        child: const Center(child: DocumentsPage())),
    SimpleSidebarItem(
        title: "События",
        wrapWord: true,
        iconFront: Icons.event,
        child: const Center(child: EventsPage())),
    SimpleSidebarItem(
        title: "Сотрудники",
        iconFront: Icons.people,
        child: const Center(child: EmployersPage())),
  ];
  final String title;

  MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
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
            SimpleSidebar(
              simpleSidebarTheme: SimpleSidebarTheme(
                  titleTextTheme: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  expandedWidth: 300,
                  expandedBackgroundColor: Colors.blueGrey,
                  selectedTextColor: Colors.white,
                  unselectedTextColor: Colors.grey,
                  selectedIconColor: Colors.white,
                  unselectedIconColor: Colors.grey),
              titleText: "Проект xxx",
              titleImage: const Icon(Icons.public),
              initialExpanded: false,
              sidebarItems: widget.sidebarItems,
              collapsedString: "Свернуть",
              expandedString: "Развернуть",
              onTapped: (value) => onTapped(value),
              toggleSidebar: (value) {
                log("Sidebar is now $value");
              },
            ),
            Expanded(
              child: AnimatedOpacity(
                opacity: isVisible ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                child: IntrinsicWidth(
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    child: widget.sidebarItems.elementAt(selected).child,
                  ),
                ),
              ),
            )
          ],
        ));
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
}