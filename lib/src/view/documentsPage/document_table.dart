
import 'package:docdb/src/bloc/documents/document_edit_form/bloc/document_edit_form_bloc.dart';
import 'package:flutter/material.dart';
import '/src/models/document.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/document_table_bloc.dart';
import '/src/bloc/documents/bloc/documentVersions_dialog/bloc/document_versions_dialog_bloc.dart';
import '/src/models/document_version.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:data_table_2/data_table_2.dart';

class DocumentTable extends StatelessWidget {
  const DocumentTable({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentTableBloc(
        dataRepository: context.read<Repository>(),
      )..add(const DocumentTableGetAllDocsRequested()),
      child: DocumentTableView(),
    );
  }
}

class DocumentTableView extends StatelessWidget {
  DocumentTableView({
    super.key,
  });

  int? columnIndexvalue = 0;
  bool sortAscending = true;


  @override
  Widget build(BuildContext context) {
    return BlocListener<DocumentTableBloc, DocumentTableState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      child: Scaffold(
        // appBar: AppBar(title: Text('My Data Table')),
        body: BlocBuilder<DocumentTableBloc, DocumentTableState>(
          builder: (context, state) {
            if (state.status == DocumentTableStatus.success) {
              return PaginatedDataTable(
                initialFirstRowIndex: state.parentIndex == -1 ? 1 : state.parentIndex,
                sortColumnIndex: columnIndexvalue,
                sortAscending: sortAscending,
                source: DocumentTableData(
                    documents: state.documents, context: context, state: state),
                columns: [
                  DataColumn(
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                    label: const Text('Номер'),
                    numeric: true,
                  ),
                  DataColumn(
                      onSort: (columnIndex, ascending) {
                        context
                            .read<DocumentTableBloc>()
                            .add(DocumentTableSort(columnIndex, ascending));
                        sortAscending = !sortAscending;
                        columnIndexvalue = columnIndex;
                      },
                      label: const Expanded(
                          child:
                              Text('Название', textAlign: TextAlign.center))),
                  DataColumn(
                    label: const Text('Дата регистрации'),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  DataColumn(
                    label: const Text('Дата выполнения'),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  DataColumn(
                    label: const Text('Выполнено'),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  DataColumn(
                    label: const Text('Владелец'),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  const DataColumn(
                    label: Text('Версия'),
                  ),
                  const DataColumn(label: Text('Наследует')),
                  const DataColumn(label: Text('История версий')),
                  const DataColumn(label: Text('Удалить'))
                ],
                columnSpacing: 30,
                horizontalMargin: 5,
                rowsPerPage: 8,
                showCheckboxColumn: false,
              );
            } else if (state.status == DocumentTableStatus.failure) {
              return const Text('error');
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }
}

class DocumentVersionList extends StatelessWidget {
  final String documentName;

  DocumentVersionList({required this.documentName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentVersionDialogBloc(
        dataRepository: context.read<Repository>(),
      )..add(DocumentVersionDialogGetDocumentVersions(documentName)),
      child: BlocBuilder<DocumentVersionDialogBloc, DocumentVersionDialogState>(
        builder: (context, state) {
          if (state.status == DocumentVersionDialogStatus.success) {
            if (state.documentsVersions.isEmpty) {
              return AlertDialog(
                title: Text(
                  documentName,
                  textAlign: TextAlign.center,
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text("Версий не найдено",
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.0,
                        ))
                  ],
                ),
              );
            }
            return AlertDialog(
              title: Text(
                documentName,
                textAlign: TextAlign.center,
              ),
              scrollable: true,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    child: Column(
                      children: state.documentsVersions.map((documentVersion) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 150,
                              child: Text(
                                'Версия: ${documentVersion.version}',
                                style: const TextStyle(fontSize: 16.0),
                              ),
                            ),
                            const SizedBox(width: 16.0),
                            SizedBox(
                              width: 250,
                              child: Text(
                                'Создано: ${documentVersion.createDate}',
                                style: const TextStyle(fontSize: 16.0),
                              ),
                            ),
                            const SizedBox(width: 16.0),
                            SizedBox(
                              width: 250,
                              child: Text(
                                'Примечание: ${documentVersion.info}',
                                style: const TextStyle(fontSize: 16.0),
                              ),
                            ),
                            const SizedBox(width: 16.0),
                            ElevatedButton(
                              onPressed: () async {
                                String fileNameWithExtension =
                                    (documentVersion.path ?? '')
                                        .split(r'\')
                                        .last;
                                String exTension =
                                    fileNameWithExtension.split('.').last;
                                await File(documentVersion.path ?? '')
                                    .copy('temp.$exTension');
                                    
                                launchUrl(
                                    Uri.file("temp.$exTension", windows: true));
                              },
                              child: const Text('Открыть файл'),
                            ),
                            const SizedBox(height: 50.0),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              actions: [
                Center(
                  child: TextButton(
                    child: const Text(
                      'Выйти',
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            );
          } else if (state.status == DocumentVersionDialogStatus.failure) {
            return const Text('error');
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}

class DocumentTableData extends DataTableSource {
  DocumentTableData({
    required this.documents,
    required this.context,
    required this.state,
  });
  final List<Document> documents;
  final BuildContext context;
  final DocumentTableState state;

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => documents.length;
  @override
  int get selectedRowCount => 0;
  @override
  DataRow getRow(int index) {
    return DataRow(
      color: state.parentIndex == index
          ? MaterialStateColor.resolveWith(
              (states) => Color.fromARGB(58, 103, 117, 103))
          : MaterialStateColor.resolveWith(
              (states) => Color.fromARGB(0, 255, 255, 255)),
      cells: [
        // Номер
        DataCell(Text(documents[index].documentId.toString())),
        // Название
        DataCell(SizedBox(
            width: 200,
            child: Tooltip(
              message: documents[index].name ?? '',
              child: Text(
                documents[index].name ?? '',
                overflow: TextOverflow.ellipsis,
              ),
            ))),
        // Дата регистрации
        DataCell(Text(documents[index].createDate ?? '')),
        // Дата выполнения
        DataCell(Text(
          documents[index].expectedCompletionDate ?? '',
          style: TextStyle(
              color: (DateTime.parse(documents[index].expectedCompletionDate ??
                          (documents[index].createDate ?? ''))
                      .isAfter(DateTime.now())
                  ? Colors.blue
                  : (documents[index].isCompleted == false
                      ? Colors.red
                      : Colors.green))),
        )),
        // Выполнено
        DataCell(TextButton(
            onPressed: () {
              context.read<DocumentTableBloc>().add(DocumentTableFieldChanged(
                  (documents[index].name ?? ''),
                  'isCompleted',
                  (documents[index].isCompleted == false ? '1' : '0')));
            },
            child: Text(
              (documents[index].isCompleted == false
                  ? 'Не выполнено'
                  : 'Выполнено'),
              style: TextStyle(
                color: Colors.white,
                backgroundColor: documents[index].isCompleted == false
                    ? Colors.blue
                    : Colors.green,
              ),
            ))),
        // Владелец
        DataCell(Text(documents[index].documentOwner ?? '')),
        //Версия
        DataCell(Text(documents[index].docvers ?? '')),
        //Наследует
        DataCell(TextButton(
            onPressed: () {
              context.read<DocumentTableBloc>().add(DocumentTableChangeParentIndex(index));
            },
            child: Text(documents[index].parentDocumentName ?? ''))),
        DataCell(TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return DocumentVersionList(
                      documentName: (documents[index].name ?? ''));
                },
              );
            },
            child: const Text(
              'Показать историю',
              style: TextStyle(color: Colors.black45, fontSize: 16),
            ))),
        DataCell(const Icon(Icons.delete_sweep), onTap: () {
          context
              .read<DocumentTableBloc>()
              .add(DocumentTableDeleted(documents[index]));
        })
      ],
    );
  }
}
