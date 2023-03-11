import 'package:flutter/material.dart';
import '/src/models/document.dart';
import '/src/bloc/document_bloc.dart';
import 'dart:async';


class DocumentTable extends StatefulWidget {
  const DocumentTable({super.key});

  @override
  State<StatefulWidget> createState() {
    return _DocumentTableState ();
  }
}

class _DocumentTableState extends State<DocumentTable> {
  void initState() {
    bloc.fetchAllDocuments();
    setUpTimedFetch();
  }

  bool _sortAscending = true;

  //Автообновление
 setUpTimedFetch() {
    Timer.periodic(Duration(milliseconds: 5000), (timer) {
      if (!mounted) return;
        bloc.fetchAllDocuments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: Text('My Data Table')),
      body: StreamBuilder<List<Document>>(
        stream: bloc.allDocuments,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return DataTable(
              sortColumnIndex: 0,
              sortAscending: _sortAscending,
              columns: _documentTableCreateColumns(snapshot),
              rows: _documentTableCreateRows(snapshot),
            );
          } else if (snapshot.hasError) {
            return Text(snapshot.error.toString());
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  List<DataRow> _documentTableCreateRows(AsyncSnapshot<List<Document>> snapshot) {
    return snapshot.hasData
    ? snapshot.data!.map<DataRow>((Document document) {
              return DataRow(cells: [
                DataCell(Text(document.documentId.toString())),
                DataCell(Text(document.name)),
                DataCell(Text(document.createDate)),
                DataCell(Text(document.documentOwner)),
                DataCell(Text(document.docvers)),
              ]);
            }).toList() : const <DataRow>[];
  }

  List<DataColumn> _documentTableCreateColumns(AsyncSnapshot<List<Document>> snapshot) {
    return const [
              DataColumn(
                label: Text('Номер'),
                numeric: true,
                ),
              DataColumn(label: Text('Название')),
              DataColumn(label: Text('Дата создания')),
              DataColumn(label: Text('Владелец')),
              DataColumn(label: Text('Версия')),
            ];
  }
}
