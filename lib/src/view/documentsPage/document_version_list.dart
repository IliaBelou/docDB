import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/documentVersions_dialog/bloc/document_versions_dialog_bloc.dart';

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
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      child: Tooltip(
                        message: documentName,
                        child: Text(
                          documentName,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(width: 20),
                    IconButton(
                      icon: Icon(Icons.copy),
                      iconSize: 20,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: documentName));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Скопировано в буфер обмена: $documentName')),
                        );
                      },
                    ),
                  ],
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
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    child: Tooltip(
                      message: documentName,
                      child: Text(
                        documentName,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  IconButton(
                    icon: Icon(Icons.copy),
                    iconSize: 20,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: documentName));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Скопировано в буфер обмена: $documentName')),
                      );
                    },
                  ),
                ],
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
                              onPressed: () => context
                                  .read<DocumentVersionDialogBloc>()
                                  .add(DocumentVersionDialogFileShow(
                                      documentVersion)),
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
