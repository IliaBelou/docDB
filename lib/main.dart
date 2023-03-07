// ignore_for_file: library_private_types_in_public_api


import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:simple_sidebar/simple_sidebar.dart';
import 'package:simple_sidebar/simple_sidebar_item.dart';
import 'package:simple_sidebar/simple_sidebar_theme.dart';
import 'package:docdb/theme.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginDemo(),
    );
  }
}

class LoginDemo extends StatefulWidget {
  const LoginDemo({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LoginDemoState createState() => _LoginDemoState();
}

class _LoginDemoState extends State<LoginDemo> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Вход в систему"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 60.0),
              child: Center(
                child: SizedBox(
                    width: 200,
                    height: 150,
                    /*decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(50.0)),*/
                    child: Image.asset('assets/images/flutter-logo.png')),
              ),
            ),
            const SizedBox(
              height: 50,
              width: 250,
              child: Padding(
                padding: EdgeInsets.only(
                    left: 15.0, right: 15.0, top: 15, bottom: 0),
                //padding: EdgeInsets.symmetric(horizontal: 15),
                child: TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Сотрудник',
                      hintText: 'Сидоров И.Н.'),
                ),
              ),
            ),
            const SizedBox(
              height: 50,
              width: 250,
              child: Padding(
                padding: EdgeInsets.only(
                    left: 15.0, right: 15.0, top: 15, bottom: 0),
                //padding: EdgeInsets.symmetric(horizontal: 15),
                child: TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Пароль',
                      hintText: 'Введите пароль'),
                ),
              ),
            ),
            const SizedBox(
              height: 50,
              width: 250,
            ),
            Container(
              height: 50,
              width: 250,
              decoration: BoxDecoration(
                  color: Colors.blue, borderRadius: BorderRadius.circular(20)),
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                      context, MaterialPageRoute(builder: (_) => MyHomePage(title: 'title',)));
                },
                child: const Text(
                  'Войти в систему',
                  style: TextStyle(color: Colors.white, fontSize: 25),
                ),
              ),
            ),
            const SizedBox(
              height: 130,
            ),
          ],
        ),
      ),
    );
  }
}

class InOutDocPage extends StatefulWidget {
  const InOutDocPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _InOutDocPageState createState() => _InOutDocPageState();
}

class _InOutDocPageState extends State<InOutDocPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Входящие и исходящие документы'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor:Colors.blueGrey,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30)
            )
            ),
      ),
      body: Column(
  children: [
    // ignore: prefer_const_constructors
    InOutDocsDataTable(),
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
              onPressed: () {
               
              },
              child: const Text(
                'Добавить',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ),
        TextButton(
              onPressed: () {
               
              },
              child: const Text(
                'Изменить',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ),
          TextButton(
              onPressed: () {
               
              },
              child: const Text(
                'Удалить',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ),
      ],
    ),
  ],
),

    );
  }
}

class InOutDocsDataTable extends StatelessWidget {
  const InOutDocsDataTable({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DataTable(
      columns: const <DataColumn>[
        DataColumn(
          label: Expanded(
            child: Text(
              'Name',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        DataColumn(
          label: Expanded(
            child: Text(
              'Age',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
        ),
        DataColumn(
          label: Expanded(
            child: Text(
              'Role',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
        ),
      ],
      rows: const <DataRow>[
        DataRow(
          cells: <DataCell>[
            DataCell(Text('Sarah')),
            DataCell(Text('19')),
            DataCell(Text('Student')),
          ],
        ),
        DataRow(
          cells: <DataCell>[
            DataCell(Text('Janine')),
            DataCell(Text('43')),
            DataCell(Text('Professor')),
          ],
        ),
        DataRow(
          cells: <DataCell>[
            DataCell(Text('William')),
            DataCell(Text('27')),
            DataCell(Text('Associate Professor')),
          ],
        ),
      ],
    );
  }
}

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _DocumentsPageState createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Документы'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor:Colors.blueGrey,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30)
            )
            ),
      ),
      body: const Center(
        child: Text('Документы'),
      ),
    );
  }
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('События'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor:Colors.blueGrey,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30)
            )
            ),
      ),
      body: const Center(
        child: Text('События'),
      ),
    );
  }
}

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
        backgroundColor:Colors.blueGrey,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30)
            )
            ),
      ),
      body: const Center(
        child: Text('Сотрудники'),
      ),
    );
  }
}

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