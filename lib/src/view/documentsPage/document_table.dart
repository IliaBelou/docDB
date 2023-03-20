import 'package:flutter/material.dart';
import '/src/models/document.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/document_table_bloc.dart';

class DocumentTable extends StatelessWidget {
  const DocumentTable({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentTableBloc(
        dataRepository: context.read<Repository>(),
      )..add(const DocumentTableGetAllDocsRequested()),
      child: const DocumentTableView(),
    );
  }
}

class DocumentTableView extends StatelessWidget {
  const DocumentTableView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<DocumentTableBloc,DocumentTableState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      child: Scaffold(
        // appBar: AppBar(title: Text('My Data Table')),
        body: BlocBuilder<DocumentTableBloc, DocumentTableState>(
          builder: (context, state) {
            if (state.status == DocumentTableStatus.success) {
              return DataTable(
                columns: _documentTableCreateColumns(state.documents),
                rows: _documentTableCreateRows(state.documents),
              );
            } else if (state.status == DocumentTableStatus.failure) {
              return Text('error');
            } else {
              return Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }

  List<DataRow> _documentTableCreateRows(List<Document> documents) {
    return documents.isNotEmpty
        ? documents.map<DataRow>((Document document) {
            return DataRow(cells: [
              DataCell(Text(document.documentId.toString())),
              DataCell(Text(document.name)),
              DataCell(Text(document.createDate)),
              DataCell(Text(document.documentOwner)),
              DataCell(Text(document.docvers)),
            ]);
          }).toList()
        : const <DataRow>[];
  }

  List<DataColumn> _documentTableCreateColumns(List<Document> documents) {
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
