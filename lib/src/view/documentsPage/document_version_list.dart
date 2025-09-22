import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/documentVersions_dialog/bloc/document_versions_dialog_bloc.dart';
import 'package:cross_file/cross_file.dart';
import 'dart:io';
import 'package:simple_icons/simple_icons.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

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
            Icon documentIcon = Icon(
              Icons.edit_document,
              color: Colors.black45,
            );
            switch (documentExtension) {
              case 'docx':
                documentIcon = const Icon(
                  SimpleIcons.microsoftword,
                  color: Colors.black45,
                );
                break;
              case 'doc':
                documentIcon = const Icon(
                  SimpleIcons.microsoftword,
                  color: Colors.black45,
                );
                break;
              case 'xlsx':
                documentIcon = const Icon(
                  SimpleIcons.microsoftexcel,
                  color: Colors.black45,
                );
                break;
              case 'jpg':
                documentIcon = const Icon(
                  SimpleIcons.jpeg,
                  color: Colors.black45,
                );
                break;
              default:
            }
            if (state.documentsVersions.isEmpty) {
              //Версии документов не найдено
              return Transform.scale(
                origin: const Offset(650, 40),
                scale: 0.75,
                child: AlertDialog(
                  alignment: Alignment.topRight,
                  title: Row(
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
                ),
              );
            }
            // Версии документы найдены
            return Transform.scale(
              origin: const Offset(650, 40),
              scale: 0.75,
              child: AlertDialog(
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
                          tooltip: 'Открыть документ в репозитории',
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
                    theme: TimelineThemeData(
                        nodePosition: 0.17, indicatorPosition: 0.05),
                    builder: TimelineTileBuilder.connectedFromStyle(
                      contentsAlign: ContentsAlign.reverse,
                      oppositeContentsBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.all(0.0),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // documentIcon,
                                const SizedBox(
                                  width: 30,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      width: 250,
                                      child: SelectableText(
                                        '${state.documentsVersions[state.documentsVersions.length - index - 1].info}',
                                        style: const TextStyle(fontSize: 16.0),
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
                                    )
                                  ],
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ColonButton(
                                      state: state,
                                      index: index,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      contentsBuilder: (context, index) => Container(
                        alignment: Alignment.topCenter,
                        child: Text(state
                                .documentsVersions[
                                    state.documentsVersions.length - index - 1]
                                .version ??
                            ""),
                      ),
                      connectorStyleBuilder: (context, index) =>
                          ConnectorStyle.solidLine,
                      indicatorStyleBuilder: (context, index) =>
                          IndicatorStyle.dot,
                      itemCount: state.documentsVersions.length,
                    ),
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

class ColonButton extends StatelessWidget {
  const ColonButton({
    required this.state,
    required this.index,
    super.key,
  });

  final DocumentVersionDialogState state;
  final int index;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2(
        customButton: const Icon(
          size: 32,
          Icons.more_horiz,
          color: Colors.black45,
        ),
        items: [
          ...MenuItems.firstItems.map(
            (item) => DropdownMenuItem<MenuItem>(
              value: item,
              child: MenuItems.buildItem(item),
            ),
          ),
        ],
        onChanged: (value) {
          MenuItems.onChanged(context, value! as MenuItem, state, index);
        },
        dropdownStyleData:  DropdownStyleData(
          width: 170,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.white,
          ),
          offset: const Offset(0, 8),
        ),
        menuItemStyleData: MenuItemStyleData(
          customHeights: [
            ...List<double>.filled(MenuItems.firstItems.length, 40),
          ],
          padding: const EdgeInsets.only(left: 16, right: 16),
        ),
      ),
    );
  }
}

class MenuItem {
  const MenuItem({
    required this.text,
    required this.icon,
  });

  final String text;
  final IconData icon;
}

abstract class MenuItems {
  static const List<MenuItem> firstItems = [open, copyToPC];
  static const open = MenuItem(text: 'Открыть', icon: Icons.file_open);
  static const copyToPC =
      MenuItem(text: 'Копировать в репозиторий', icon: Icons.copy);

  static Widget buildItem(MenuItem item) {
    return Transform.scale(
      scale: 0.75,
      child: Row(
        children: [
          Icon(item.icon, color: Colors.black45, size: 22),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            child: Text(
              item.text,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void onChanged(BuildContext context, MenuItem item,
      DocumentVersionDialogState state, int index) {
    switch (item) {
      case MenuItems.open:
        context.read<DocumentVersionDialogBloc>().add(
            DocumentVersionDialogFileShow(state.documentsVersions[
                state.documentsVersions.length - index - 1]));
        break;
      case MenuItems.copyToPC:
        context.read<DocumentVersionDialogBloc>().add(
            DocumentVersionDialogCopyVersionToLocalRepository(
                state.documentsVersions[
                    state.documentsVersions.length - index - 1]));
        break;
    }
  }
}
