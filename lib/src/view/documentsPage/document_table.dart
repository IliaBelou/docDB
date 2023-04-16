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
    return BlocListener<DocumentTableBloc, DocumentTableState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      child: Scaffold(
        // appBar: AppBar(title: Text('My Data Table')),
        body: BlocBuilder<DocumentTableBloc, DocumentTableState>(
          builder: (context, state) {
            if (state.status == DocumentTableStatus.success) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    columnSpacing: 20,
                    columns: _documentTableCreateColumns(state.documents),
                    rows: _documentTableCreateRows(
                        state.documents, context, state),
                    // Возможность выбора строк
                    //showCheckboxColumn: true,
                    //onSelectAll: (isSelectedAll) {},
                  ),
                ),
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

  List<DataRow> _documentTableCreateRows(List<Document> documents,
      BuildContext context, DocumentTableState state) {
    return documents.isNotEmpty
        ? documents.map<DataRow>((Document document) {
            return DataRow(
                cells: [
                  // Номер
                  DataCell(Text(document.documentId.toString())),
                  // Название
                  DataCell(SizedBox(
                      width: 200,
                      child: Tooltip(
                        message: document.name ?? '',
                        child: Text(
                          document.name ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))),
                  // Дата регистрации
                  DataCell(Text(document.createDate ?? '')),
                  // Дата выполнения
                  DataCell(Text(
                    document.expectedCompletionDate ?? '',
                    style: TextStyle(
                        color: (DateTime.parse(
                                    document.expectedCompletionDate ??
                                        (document.createDate ?? ''))
                                .isAfter(DateTime.now())
                            ? Colors.blue
                            : (document.isCompleted == false ? Colors.red : Colors.green))),
                  )),
                  // Выполнено
                  DataCell(TextButton(
                      onPressed: () {
                       context
                        .read<DocumentTableBloc>()
                        .add(DocumentTableFieldChanged((document.name ?? ''), 'isCompleted', (document.isCompleted == false ? '1' : '0') ));
                      },
                      child: Text(
                      (document.isCompleted == false
                            ? 'Не выполнено'
                            : 'Выполнено'),
                      style: TextStyle(
                        color: Colors.white,
                        backgroundColor: document.isCompleted == false
                            ? Colors.blue
                            : Colors.green,
                      ),
                    ))),
                  // Владелец
                  DataCell(Text(document.documentOwner ?? '')),
                  DataCell(Text(document.docvers ?? '')),
                  DataCell(Text(document.parentDocumentName ?? '')),
                  DataCell(TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return DocumentVersionList(
                                documentName: (document.name ?? ''));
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
                        .add(DocumentTableDeleted(document));
                  })
                ],
                /*selected: state.documentsSelected.contains(document),
                onSelectChanged: (bool? selected) {
                  if (selected == true) {
                    context
                        .read<DocumentTableBloc>()
                        .add(DocumentTableDocSelected(document));
                  } else {
                    context
                        .read<DocumentTableBloc>()
                        .add(DocumentTableDocUnSelected(document));
                  }
                }*/);
          }).toList()
        : const <DataRow>[];
  }

  List<DataColumn> _documentTableCreateColumns(List<Document> documents) {
    return [
      const DataColumn(
        label: Text('Номер'),
        numeric: true,
      ),
      const DataColumn(
          label:
              Expanded(child: Text('Название', textAlign: TextAlign.center))),
      DataColumn(label: const Text('Дата регистрации'),onSort: (columnIndex, ascending) => {}),
      const DataColumn(label: Text('Дата выполнения')),
      const DataColumn(label: Text('Выполнено')),
      const DataColumn(label: Text('Владелец')),
      const DataColumn(label: Text('Версия')),
      const DataColumn(label: Text('Наследует')),
      const DataColumn(label: Text('История версий')),
      const DataColumn(label: Text('Удалить'))
    ];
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
