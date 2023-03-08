import 'package:flutter/material.dart';
import '/src/models/document.dart';
import '/src/blocs/document_block.dart';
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
              columns: const [
                DataColumn(label: Text('Номер')),
                DataColumn(label: Text('Название')),
                DataColumn(label: Text('Дата создания')),
                DataColumn(label: Text('Владелец')),
                DataColumn(label: Text('Версия')),
              ],
              rows: snapshot.hasData
      ? snapshot.data!.map<DataRow>((Document document) {
                return DataRow(cells: [
                  DataCell(Text(document.documentId.toString())),
                  DataCell(Text(document.name)),
                  DataCell(Text(document.createDate)),
                  DataCell(Text(document.documentOwner.toString())),
                  DataCell(Text(document.docvers.toString())),
                ]);
              }).toList() : const <DataRow>[],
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
}
