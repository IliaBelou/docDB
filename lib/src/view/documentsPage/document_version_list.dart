import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/documentVersions_dialog/bloc/document_versions_dialog_bloc.dart';
import 'package:cross_file/cross_file.dart';
import 'dart:io';

class DocumentVersionList extends StatelessWidget {
  final String documentName;

  DocumentVersionList(
      {required this.documentName, required this.openDocumentEdit});
  final Function(List<XFile>) openDocumentEdit;

  List<XFile> getFile(String documentName) {
    String separator, separatorWithQuoting;
    if (Platform.isWindows) {
      separator = r'\';
      separatorWithQuoting = '\\';
    } else {
      separator = r'/';
      separatorWithQuoting = '/';
    }
    String repoName = "localRepository";
    String path =
        '${Directory.current.path}$separator$repoName$separator${documentName}';
    XFile file = XFile(path);
    List<XFile> files = [];
    files.add(file);
    return files;
  }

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
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.copy),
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
                  const SizedBox(width: 20),
                  IconButton(
                    icon: const Icon(Icons.copy),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        onPressed: () => {
                          context.read<DocumentVersionDialogBloc>().add(
                              DocumentVersionDialogShowDocumentInRepository(
                                  documentName))
                        },
                        icon: const Icon(Icons.file_open),
                        tooltip: 'Открыть документ из локального репозитория',
                      ),
                      IconButton(
                        onPressed: () =>
                            {openDocumentEdit(getFile(documentName))},
                        icon: const Icon(Icons.file_download),
                        tooltip: 'Создать новую версию документа',
                      ),
                      IconButton(
                        onPressed: () => {
                          context.read<DocumentVersionDialogBloc>().add(
                              DocumentVersionDialogGetDocumentVersions(
                                  documentName))
                        },
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Обновить',
                      ),
                      // IconButton(
                      //   onPressed: () => {
                      //     context.read<DocumentVersionDialogBloc>().add(
                      //         DocumentVersionDialogSendEmail(
                      //             documentName))
                      //   },
                      //   icon: const Icon(Icons.mail),
                      //   tooltip: 'отправить по почте',
                      // ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SingleChildScrollView(
                    child: Column(
                      children: state.documentsVersions
                          .map((documentVersion) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 150,
                                  child: SelectableText(
                                    'Версия: ${documentVersion.version}',
                                    style: const TextStyle(fontSize: 16.0),
                                  ),
                                ),
                                const SizedBox(width: 16.0),
                                SizedBox(
                                  width: 250,
                                  child: SelectableText(
                                    'Создано: ${documentVersion.createDate}',
                                    style: const TextStyle(fontSize: 16.0),
                                  ),
                                ),
                                const SizedBox(width: 16.0),
                                SizedBox(
                                  width: 250,
                                  child: SelectableText(
                                    'Примечание: ${documentVersion.info}',
                                    style: const TextStyle(fontSize: 16.0),
                                  ),
                                ),
                                const SizedBox(width: 16.0),
                                SizedBox(
                                  width: 250,
                                  child: SelectableText(
                                    'сотрудник: ${documentVersion.creatorEmployee}',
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
                                const SizedBox(width: 20.0),
                                ElevatedButton(
                                  onPressed: () => {
                                    context.read<DocumentVersionDialogBloc>().add(
                                        DocumentVersionDialogCopyVersionToLocalRepository(
                                            documentVersion))
                                  },
                                  child: const Text('В репозиторий'),
                                ),
                              ],
                            );
                          })
                          .toList()
                          .reversed
                          .toList(),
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
