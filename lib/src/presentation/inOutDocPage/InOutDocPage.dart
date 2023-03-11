import 'package:flutter/material.dart';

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