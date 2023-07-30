import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/src/models/document.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/bloc/documents/bloc/document_table_bloc.dart';
import '/src/view/documentsPage/document_version_list.dart';
import 'package:simple_icons/simple_icons.dart';
import 'package:cross_file/cross_file.dart';
import 'package:filter_list/filter_list.dart';

class DocumentTable extends StatelessWidget {
  DocumentTable({super.key, required this.openDocumentEdit});

  final Function(List<XFile>) openDocumentEdit;
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentTableBloc(
        dataRepository: context.read<Repository>(),
      )
        ..add(const DocumentTableGetAllDocsRequested())
        ..add(const DocumentTableGetUpdateAllDocsSubscription()),
      child: DocumentTableView(openDocumentEdit: openDocumentEdit),
    );
  }
}

class DocumentTableView extends StatelessWidget {
  DocumentTableView({super.key, required this.openDocumentEdit});

  int? columnIndexvalue = 0;
  bool sortAscending = true;
  final Function(List<XFile>) openDocumentEdit;
  final documentPaginatedDatatablKey = GlobalKey<PaginatedDataTableState>();

  //Окно с выбором тэгов
  Future<List<String>> openTagsDialog(List<String> tagslist,
      List<String> tagListMemory, BuildContext context) async {
    List<String> tags = tagslist.map((tag) => tag.toString()).toList();
    List<String> tagListSelected = const [];
    await FilterListDialog.display<String>(
      applyButtonText: 'Применить',
      resetButtonText: 'Сбросить',
      allButtonText: 'Выбрать все',
      selectedItemsText: 'Выбранные тэги',
      hideSearchField: true,
      height: 400,
      width: 400,
      context,
      listData: tags,
      selectedListData: tagListMemory,
      choiceChipLabel: (tag) => tag,
      validateSelectedItem: (list, val) => list?.contains(val) ?? false,
      onItemSearch: (tag, query) {
        return tag.toLowerCase().contains(query.toLowerCase());
      },
      onApplyButtonClick: (list) {
        if (list != null) {
          tagListSelected = List.from(list);
          context
              .read<DocumentTableBloc>()
              .add(DocumentTableChangeSelectedTags(tagListSelected));
        }
        Navigator.pop(context);
      },
    );
    return tagListSelected;
  }

  @override
  Widget build(BuildContext context) {
    FocusNode searchField = FocusNode();
    return BlocListener<DocumentTableBloc, DocumentTableState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      child: Scaffold(
        // appBar: AppBar(title: Text('My Data Table')),
        body: BlocBuilder<DocumentTableBloc, DocumentTableState>(
          buildWhen: (previous, current) =>
              previous != current &&
              previous.docToFindStr == current.docToFindStr,
          builder: (context, state) {
            TextEditingController docToFindController =
                TextEditingController(text: state.docToFindStr);
            docToFindController.selection = TextSelection.collapsed(
                offset: docToFindController.text.length);
            if (state.status == DocumentTableStatus.success) {
              columnIndexvalue = state.columnIndex;
              sortAscending = state.ascending;
              return PaginatedDataTable(
                key: documentPaginatedDatatablKey,
                header: TextField(
                  controller: docToFindController,
                  focusNode: searchField,
                  onChanged: (findStr) => {
                    context
                        .read<DocumentTableBloc>()
                        .add(DocumentTableChangedocToFindStr(findStr))
                  },
                  onSubmitted: (value) => {
                    context
                        .read<DocumentTableBloc>()
                        .add(const DocumentTableFilter()),
                    searchField.requestFocus(),
                  },
                  decoration:
                      const InputDecoration(labelText: 'Найти документ'),
                ),
                actions: <IconButton>[
                  IconButton(
                    onPressed: () => {
                      context
                          .read<DocumentTableBloc>()
                          .add(const DocumentTableFilter())
                    },
                    icon: const Icon(Icons.find_in_page),
                    tooltip: 'Поиск документов',
                  ),
                  IconButton(
                    onPressed: () async {
                      await openTagsDialog(
                          state.tags, state.tagsSelected, context);
                      context
                          .read<DocumentTableBloc>()
                          .add(const DocumentTableGetAllDocsRequested());
                    },
                    icon: const Icon(Icons.tag),
                    tooltip: 'Поиск по тэгам',
                  ),
                  IconButton(
                    onPressed: ()  {
                     context.read<DocumentTableBloc>().add(DocumentTableDocNamesToShort(!state.docNameToShort));
                    },
                    icon: state.docNameToShort ? Icon(Icons.label_off) : Icon(Icons.label) ,
                    tooltip: 'отображение тэгов',
                  ),
                  IconButton(
                    onPressed: () => {
                      context
                          .read<DocumentTableBloc>()
                          .add(const DocumentTableGetAllDocsRequested())
                    },
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Обновить',
                  ),
                ],
                //initialFirstRowIndex:
                //    state.parentIndex == -1 ? 1 : state.parentIndex,
                sortColumnIndex: columnIndexvalue,
                sortAscending: sortAscending,
                source: DocumentTableData(
                    documents: state.filteredDocuments,
                    context: context,
                    state: state,
                    openDocumentEdit: openDocumentEdit,
                    tableKey: documentPaginatedDatatablKey),
                columns: [
                  //Номер
                  DataColumn(
                    // onSort: (columnIndex, ascending) {
                    //   context
                    //       .read<DocumentTableBloc>()
                    //       .add(DocumentTableSort(columnIndex, ascending));
                    //   sortAscending = !sortAscending;
                    //   columnIndexvalue = columnIndex;
                    // },
                    label: const Expanded(
                      child: Text(
                        '',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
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
                      label: Expanded(
                          child: Row(
                        children: [
                          SizedBox(
                            width: 35,
                          ),
                          Text(
                            'Название',
                            style: TextStyle(color: Colors.black45),
                            textAlign: TextAlign.start,
                          ),
                        ],
                      ))),
                  DataColumn(
                    label: const Expanded(
                      child: Text(
                        'Дата',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
//                   DataColumn(
//                     label: const Expanded(
//                       child: Text(
//                         '''
// Дата
// выполнения
// ''',
//                         style: TextStyle(color: Colors.black45),
//                         textAlign: TextAlign.start,
//                       ),
//                     ),
//                     onSort: (columnIndex, ascending) {
//                       context
//                           .read<DocumentTableBloc>()
//                           .add(DocumentTableSort(columnIndex, ascending));
//                       sortAscending = !sortAscending;
//                       columnIndexvalue = columnIndex;
//                     },
//                   ),
                  DataColumn(
                    label: const Expanded(
                      child: Text(
                        'Изменено',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  DataColumn(
                    label: const Expanded(
                      child: Text(
                        'До исполнения',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  DataColumn(
                    label: const Expanded(
                      child: Text(
                        'Владелец',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    onSort: (columnIndex, ascending) {
                      context
                          .read<DocumentTableBloc>()
                          .add(DocumentTableSort(columnIndex, ascending));
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                    },
                  ),
                  // const DataColumn(
                  //   label: Expanded(
                  //     child: Text(
                  //       'Версия',
                  //       style: TextStyle(color: Colors.black45),
                  //       textAlign: TextAlign.center,
                  //     ),
                  //   ),
                  // ),
                  // const DataColumn(
                  //     label: Expanded(
                  //   child: Text(
                  //     'Наследует',
                  //     style: TextStyle(color: Colors.black45),
                  //     textAlign: TextAlign.center,
                  //   ),
                  // )),
                  const DataColumn(
                      label: Expanded(
                    child: Text(
                      'История версий',
                      style: TextStyle(color: Colors.black45),
                      textAlign: TextAlign.center,
                    ),
                  )),
                  const DataColumn(
                      label: Expanded(
                    child: Text(
                      'Удалить',
                      style: TextStyle(color: Colors.black45),
                      textAlign: TextAlign.center,
                    ),
                  ))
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

class DocumentTableData extends DataTableSource {
  DocumentTableData(
      {required this.documents,
      required this.context,
      required this.state,
      required this.openDocumentEdit,
      required this.tableKey});
  final List<Document> documents;
  final BuildContext context;
  final DocumentTableState state;
  final Function(List<XFile>) openDocumentEdit;
  final GlobalKey<PaginatedDataTableState> tableKey;

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => documents.length;
  @override
  int get selectedRowCount => 0;
  @override
  DataRow getRow(int index) {
    String? documentExtension = documents[index].name?.split(r'.').last;
    Icon nameIcon = Icon(Icons.edit_document);
    switch (documentExtension) {
      case 'docx':
        nameIcon = const Icon(SimpleIcons.microsoftword);
        break;
      case 'doc':
        nameIcon = const Icon(SimpleIcons.microsoftword);
        break;
      case 'xlsx':
        nameIcon = const Icon(SimpleIcons.microsoftexcel);
        break;
      case 'jpg':
        nameIcon = const Icon(SimpleIcons.jpeg);
        break;
      default:
    }
    return DataRow(
      color: state.parentIndex == index
          ? MaterialStateColor.resolveWith(
              (states) => Color.fromARGB(58, 103, 117, 103))
          : MaterialStateColor.resolveWith(
              (states) => Color.fromARGB(0, 255, 255, 255)),
      cells: [
        // // // Номер
        DataCell(Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(''),
          ],
        )),
        //Название
        DataCell(SizedBox(
            width: 350,
            child: Row(
              children: [
                nameIcon,
                const SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: 250,
                  child: Tooltip(
                    message: documents[index].name ?? '',
                    child: Text(
                      state.docNameToShort
                          ? deleteTagFromDocName(documents[index].name ?? '')
                          : documents[index].name ?? '',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ))),
        // Дата регистрации
        DataCell(Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(stringDateToDisplayFormat(documents[index].createDate ?? "")),
          ],
        )),
        // // Дата выполнения
        // DataCell(Row(
        //   mainAxisAlignment: MainAxisAlignment.start,
        //   children: [
        //     Text(stringDateToDisplayFormat(documents[index].expectedCompletionDate ?? "")),
        //     const SizedBox(
        //       width: 5,
        //     ),
        //     Icon(
        //       Icons.circle,
        //       color: (DateTime.parse(documents[index].expectedCompletionDate ??
        //                   (documents[index].createDate ?? ''))
        //               .isAfter(DateTime.now())
        //           ? Colors.blue
        //           : (documents[index].isCompleted == false
        //               ? Colors.red
        //               : Colors.green)),
        //       size: 15,
        //     ),
        //   ],
        // )),
        // Дата последнего изменения
        DataCell(Container(
          alignment: Alignment.center,
          child: Text(
              '\t(${getDaysDifference(documents[index].lastChangedDate ?? "", DateTime.now().toString())} дн.)'),
        )),
        // Выполнено
        DataCell(TextButton(
            style: TextButton.styleFrom(
              fixedSize: Size(100, 15),
              // backgroundColor: documents[index].isCompleted == false
              //     ? Color.fromARGB(10, 33, 149, 243)
              //     : Color.fromARGB(10, 76, 175, 79),
              elevation: 1,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5))),
            ),
            onPressed: () {
              context.read<DocumentTableBloc>().add(DocumentTableFieldChanged(
                  (documents[index].name ?? ''),
                  'isCompleted',
                  (documents[index].isCompleted == false ? '1' : '0')));
            },
            child: Text(
              (documents[index].isCompleted == false
                  ? '\t${getDaysDifference(documents[index].expectedCompletionDate ?? "", DateTime.now().toString())} дн.'
                  : 'Выполнено'),
              style: const TextStyle(
                color: Colors.black54,
              ),
            ))),
        // Владелец
        DataCell(Text(documents[index].documentOwner ?? '')),
        // //Версия
        // DataCell(Text(documents[index].docvers ?? '')),
        // //Наследует
        // DataCell(TextButton(
        //     onPressed: () {
        //       int parentIndex = state.filteredDocuments.indexWhere((element) =>
        //           element.name ==
        //           (state.filteredDocuments[index].parentDocumentName ?? ''));
        //       context
        //           .read<DocumentTableBloc>()
        //           .add(DocumentTableChangeParentIndex(index));
        //       tableKey.currentState?.pageTo(parentIndex);
        //     },
        //     child: SizedBox(
        //         width: 150,
        //         child: Row(
        //           children: [
        //             SizedBox(
        //               width: 100,
        //               child: Tooltip(
        //                 message: documents[index].parentDocumentName ?? '',
        //                 child: Text(
        //                   documents[index].parentDocumentName ?? '',
        //                   overflow: TextOverflow.ellipsis,
        //                 ),
        //               ),
        //             ),
        //           ],
        //         )))),
        DataCell(TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return DocumentVersionList(
                      documentName: (documents[index].name ?? ''),
                      openDocumentEdit: openDocumentEdit);
                },
              );
            },
            child: const Text(
              'Показать историю',
              style: TextStyle(color: Colors.black45, fontSize: 16),
            ))),
        DataCell(const Center(child: Icon(Icons.delete_sweep)), onTap: () {
          context
              .read<DocumentTableBloc>()
              .add(DocumentTableDeleted(documents[index]));
        })
      ],
    );
  }
}

String getDaysDifference(String firstDate, String secondDate) {
  DateTime secondDateDt;
  DateTime firstDateDt;
  try {
    firstDateDt = DateTime.parse(firstDate);
  } catch (e) {
    firstDateDt = DateTime.now();
  }
  try {
    secondDateDt = DateTime.parse(secondDate);
  } catch (e) {
    secondDateDt = DateTime.now();
  }
  Duration difference = secondDateDt.difference(firstDateDt);
  int daysDifference = difference.inDays < 0 ? 0 : difference.inDays;

  return daysDifference.toString();
}

String stringDateToDisplayFormat(String date) {
  DateTime? formatDate = DateTime.tryParse(date);
  return DateFormat("dd.MM.yyyy").format(formatDate!);
}

String deleteTagFromDocName(String docName) {
  return docName.replaceFirst(RegExp(r'^\[\s*(.+?)\]\s'), "");
}
