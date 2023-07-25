import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/documentVersions_dialog/bloc/document_versions_dialog_bloc.dart';
import 'package:cross_file/cross_file.dart';
import 'dart:io';
import 'package:simple_icons/simple_icons.dart';
import 'package:timelines/timelines.dart';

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
      )
        ..add(DocumentVersionDialogGetDocumentVersions(documentName))
        ..add(const DocumentVersionDialogUpdateAllVersionSubscription()),
      child: BlocBuilder<DocumentVersionDialogBloc, DocumentVersionDialogState>(
        builder: (context, state) {
          if (state.status == DocumentVersionDialogStatus.success) {
            String? documentExtension = documentName.split(r'.').last;
            Icon documentIcon = Icon(Icons.edit_document);
            switch (documentExtension) {
              case 'docx':
                documentIcon = const Icon(SimpleIcons.microsoftword);
                break;
              case 'doc':
                documentIcon = const Icon(SimpleIcons.microsoftword);
                break;
              case 'xlsx':
                documentIcon = const Icon(SimpleIcons.microsoftexcel);
                break;
              case 'jpg':
                documentIcon = const Icon(SimpleIcons.jpeg);
                break;
              default:
            }
            if (state.documentsVersions.isEmpty) {
              //Версии документов не найдено
              return AlertDialog(
                alignment: Alignment.topRight,
                title:                   Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 20),
                      SizedBox(
                        width: 400,
                        child: Tooltip(
                          message: documentName,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                documentName,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close),
                            iconSize: 20,
                            tooltip: 'Закрыть',
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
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
            // Версии документы найдены
            return AlertDialog(
              alignment: Alignment.topRight,
              title: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 20),
                      SizedBox(
                        width: 400,
                        child: Tooltip(
                          message: documentName,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 300,
                                child: Text(
                                  documentName,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy),
                                iconSize: 20,
                                onPressed: () {
                                  Clipboard.setData(
                                      ClipboardData(text: documentName));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            'Скопировано в буфер обмена: $documentName')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close),
                            iconSize: 20,
                            tooltip: 'Закрыть',
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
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
                        icon: state.newVersionInRepo == false
                            ? const Icon(Icons.file_download_done)
                            : const Icon(
                                Icons.file_download_sharp,
                                color: Colors.lightGreen,
                              ),
                        tooltip: state.newVersionInRepo == false
                            ? 'Создать новую версию документа: в репозитории нет новой версии'
                            : 'Создать новую версию документа: в репозитории новая версия ${state.newVersionLastModified}',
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
                    ],
                  ),
                ],
              ),
              scrollable: false,
              content: SingleChildScrollView(
                child: FixedTimeline.tileBuilder(
                  theme: TimelineThemeData(nodePosition: 0.75),
                  builder: TimelineTileBuilder.connectedFromStyle(
                    contentsAlign: ContentsAlign.basic,
                    oppositeContentsBuilder: (context, index) => Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Row(
                                  children: [
                                    documentIcon,
                                    const SizedBox(
                                      width: 30,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        SizedBox(
                                          width: 250,
                                          child: SelectableText(
                                            '${state.documentsVersions[state.documentsVersions.length - index - 1].info}',
                                            style:
                                                const TextStyle(fontSize: 16.0),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 250,
                                          child: SelectableText(
                                            'Изменено: ${state.documentsVersions[state.documentsVersions.length - index - 1].createDate}',
                                            style: const TextStyle(
                                              fontSize: 16.0,
                                              color: Colors.black45,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 250,
                                          child: SelectableText(
                                            '${state.documentsVersions[state.documentsVersions.length - index - 1].creatorEmployee}',
                                            style: const TextStyle(
                                              fontSize: 16.0,
                                              color: Colors.black45,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 15,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              onPressed: () => {
                                                context
                                                    .read<
                                                        DocumentVersionDialogBloc>()
                                                    .add(DocumentVersionDialogFileShow(
                                                        state.documentsVersions[
                                                            state.documentsVersions
                                                                    .length -
                                                                index -
                                                                1]))
                                              },
                                              icon: const Icon(
                                                Icons.file_open_outlined,
                                                color: Colors.black45,
                                              ),
                                              tooltip: 'Открыть файл',
                                            ),
                                            const SizedBox(
                                              width: 15,
                                            ),
                                            IconButton(
                                              onPressed: () => {
                                                context
                                                    .read<
                                                        DocumentVersionDialogBloc>()
                                                    .add(DocumentVersionDialogCopyVersionToLocalRepository(
                                                        state.documentsVersions[
                                                            state.documentsVersions
                                                                    .length -
                                                                index -
                                                                1]))
                                              },
                                              icon: const Icon(
                                                Icons.file_copy_outlined,
                                                color: Colors.black45,
                                              ),
                                              tooltip:
                                                  'Копировать версию на локальный репозиторий',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 15,
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                    contentsBuilder: (context, index) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(state
                                .documentsVersions[
                                    state.documentsVersions.length - index - 1]
                                .version ??
                            ""),
                      ),
                    ),
                    connectorStyleBuilder: (context, index) =>
                        ConnectorStyle.solidLine,
                    indicatorStyleBuilder: (context, index) =>
                        IndicatorStyle.dot,
                    itemCount: state.documentsVersions.length,
                  ),
                ),
              ),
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
