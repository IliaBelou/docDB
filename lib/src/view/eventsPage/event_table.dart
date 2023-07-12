import 'package:docdb/src/bloc/events/bloc/event_edit_form_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import '/src/models/event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import 'package:simple_icons/simple_icons.dart';
import 'package:cross_file/cross_file.dart';
import '/src/bloc/events/bloc/event_table_bloc.dart';
import '/src/view/eventsPage/event_edit_form.dart';
import 'package:filter_list/filter_list.dart';
import '/src/view/documentsPage/document_version_list.dart';
import '/src/widgets/graphView.dart';

class EventTable extends StatelessWidget {
  EventTable({super.key, required this.openDocumentEdit});
  final Function(List<XFile>) openDocumentEdit;
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EventTableBloc(
        dataRepository: context.read<Repository>(),
      )
        ..add(const EventTableGetAllEventsRequested())
        ..add(const EventTableGetUpdateAllEventSubscription()),
      child: EventTableView(openDocumentEdit: openDocumentEdit),
    );
  }
}

class EventTableView extends StatelessWidget {
  EventTableView({super.key, required this.openDocumentEdit});

  int? columnIndexvalue = 1;
  bool sortAscending = true;
  final Function(List<XFile>) openDocumentEdit;
  final eventPaginatedDatatablKey = GlobalKey<PaginatedDataTableState>();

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
              .read<EventTableBloc>()
              .add(EventTableChangeSelectedTags(tagListSelected));
        }
        Navigator.pop(context);
      },
    );
    return tagListSelected;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EventTableBloc, EventTableState>(
      listenWhen: (previous, current) {
        debugPrint(listEquals(
                previous.dependencyGraphEvents, current.dependencyGraphEvents)
            .toString());
        return listEquals(previous.dependencyGraphEvents,
                current.dependencyGraphEvents) ==
            false;
      },
      listener: (context, state) {
        if (state.dependencyGraphEvents.length < 2) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('У события нет зависимостей')),
          );
        } else {
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return TreeViewPage(
                    events: state.dependencyGraphEvents,
                    openDocumentEdit: openDocumentEdit);
              });
        }
      },
      child: Scaffold(
        // appBar: AppBar(title: Text('My Data Table')),
        body: BlocBuilder<EventTableBloc, EventTableState>(
          buildWhen: (previous, current) =>
              previous != current &&
              previous.eventToFindStr == current.eventToFindStr,
          builder: (context, state) {
            TextEditingController eventToFindController =
                TextEditingController(text: state.eventToFindStr);
            if (state.status == EventTableStatus.success) {
              columnIndexvalue = state.columnIndex;
              sortAscending = state.ascending;
              return PaginatedDataTable(
                key: eventPaginatedDatatablKey,
                header: TextField(
                  controller: eventToFindController,
                  onChanged: (findStr) => {
                    context
                        .read<EventTableBloc>()
                        .add(EventTableChangeEventToFindStr(findStr))
                  },
                  decoration: const InputDecoration(labelText: 'Найти событие'),
                ),
                actions: <IconButton>[
                  IconButton(
                    onPressed: () => {
                      context
                          .read<EventTableBloc>()
                          .add(const EventTableFilter())
                    },
                    icon: const Icon(Icons.find_in_page),
                    tooltip: 'Поиск событий',
                  ),
                  IconButton(
                    onPressed: () async {
                      await openTagsDialog(
                          state.tags, state.tagsSelected, context);
                      context
                          .read<EventTableBloc>()
                          .add(const EventTableGetAllEventsRequested());
                    },
                    icon: const Icon(Icons.tag),
                    tooltip: 'Поиск по тэгам',
                  ),
                  IconButton(
                    onPressed: () => {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return EventAddDialog();
                        },
                      )
                    },
                    icon: const Icon(Icons.add_comment),
                    tooltip: 'Добавить событие',
                  ),
                  IconButton(
                    onPressed: () => {
                      if (state.dependencyGraphEvents.length < 2)
                        {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('У события нет зависимостей')),
                          )
                        }
                      else
                        {
                          showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return TreeViewPage(
                                    events: state.dependencyGraphEvents,
                                    openDocumentEdit: openDocumentEdit);
                              })
                        }
                    },
                    icon: const Icon(Icons.auto_graph),
                    tooltip: 'Граф',
                  ),
                  IconButton(
                    onPressed: () => {
                      context
                          .read<EventTableBloc>()
                          .add(const EventTableGetAllEventsRequested())
                    },
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Обновить',
                  ),
                ],
                //initialFirstRowIndex:
                //    state.parentIndex == -1 ? 1 : state.parentIndex,
                sortColumnIndex: columnIndexvalue,
                sortAscending: sortAscending,
                source: EventTableData(
                    events: state.filteredEvents,
                    context: context,
                    state: state,
                    openDocumentEdit: openDocumentEdit,
                    tableKey: eventPaginatedDatatablKey),
                columns: [
                  DataColumn(
                    onSort: (columnIndex, ascending) {
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                      context
                          .read<EventTableBloc>()
                          .add(EventTableSort(columnIndex, ascending));
                    },
                    label: const Expanded(
                      child: Text(
                        'Номер',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                      onSort: (columnIndex, ascending) {
                        sortAscending = !sortAscending;
                        columnIndexvalue = columnIndex;
                        context
                            .read<EventTableBloc>()
                            .add(EventTableSort(columnIndex, ascending));
                      },
                      label: const Expanded(
                          child: Text(
                        'Дата',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ))),
                  DataColumn(
                    label: const Expanded(
                      child: Text(
                        'Тип события',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    onSort: (columnIndex, ascending) {
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                      context
                          .read<EventTableBloc>()
                          .add(EventTableSort(columnIndex, ascending));
                    },
                  ),
                  DataColumn(
                    label: const Expanded(
                      child: Text(
                        'Организация',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    onSort: (columnIndex, ascending) {
                      sortAscending = !sortAscending;
                      columnIndexvalue = columnIndex;
                      context
                          .read<EventTableBloc>()
                          .add(EventTableSort(columnIndex, ascending));
                    },
                  ),
                  const DataColumn(
                    label: Expanded(
                      child: Text(
                        'Документ',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const DataColumn(
                    label: Expanded(
                      child: Text(
                        'Версия',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const DataColumn(
                    label: Center(
                      child: Text(
                        'Событие до',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const DataColumn(
                    label: Expanded(
                      child: Text(
                        'Содержание',
                        style: TextStyle(color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const DataColumn(
                      label: Expanded(
                    child: Text(
                      'Событие после',
                      style: TextStyle(color: Colors.black45),
                      textAlign: TextAlign.center,
                    ),
                  )),
                  const DataColumn(
                      label: Expanded(
                    child: Text(
                      'Сотрудник',
                      style: TextStyle(color: Colors.black45),
                      textAlign: TextAlign.center,
                    ),
                  )),
                  const DataColumn(
                      label: Expanded(
                    child: Text(
                      'Прочитано',
                      style: TextStyle(color: Colors.black45),
                      textAlign: TextAlign.center,
                    ),
                  )),
                  const DataColumn(
                      label: Expanded(
                    child: Text(
                      'Граф',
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
            } else if (state.status == EventTableStatus.failure) {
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

class EventTableData extends DataTableSource {
  EventTableData(
      {required this.events,
      required this.context,
      required this.state,
      required this.openDocumentEdit,
      required this.tableKey});
  final List<Event> events;
  final BuildContext context;
  final EventTableState state;
  final Function(List<XFile>) openDocumentEdit;
  final GlobalKey<PaginatedDataTableState> tableKey;

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => events.length;
  @override
  int get selectedRowCount => 0;
  @override
  DataRow getRow(int index) {
    Icon nameIcon = const Icon(Icons.event);
    switch (events[index].eventType) {
      case 'Входящая почта':
        nameIcon = const Icon(Icons.mail);
        break;
      case 'Исходящая почта':
        nameIcon = const Icon(Icons.mail);
        break;
      case 'Документ добавлен':
        nameIcon = const Icon(Icons.folder);
        break;
      case 'Документ удален':
        nameIcon = const Icon(Icons.folder);
        break;
      case 'Входящий документ':
        nameIcon = const Icon(Icons.folder);
        break;
      case 'Исходящий документ':
        nameIcon = const Icon(Icons.folder);
        break;
      case 'Телефонный разговор':
        nameIcon = const Icon(Icons.phone);
        break;
      case 'Видеозвонок':
        nameIcon = const Icon(Icons.video_call);
        break;
      case 'Приказ':
        nameIcon = const Icon(Icons.online_prediction_rounded);
        break;
      case 'Совещание':
        nameIcon = const Icon(Icons.meeting_room);
        break;
      case 'Заметка':
        nameIcon = const Icon(Icons.note);
        break;
      case 'Встреча':
        nameIcon = const Icon(Icons.emoji_people);
        break;
      default:
    }
    return DataRow(
      color: state.focusIndex == index
          ? MaterialStateColor.resolveWith(
              (states) => Color.fromARGB(58, 103, 117, 103))
          : MaterialStateColor.resolveWith(
              (states) => Color.fromARGB(0, 255, 255, 255)),
      cells: [
        // Номер
        DataCell(SizedBox(
            width: 25,
            child: Center(child: Text(events[index].eventId.toString())))),
        // Дата
        DataCell(Center(child: Text(events[index].createDate ?? ''))),
        // Тип события
        DataCell(SizedBox(
            width: 250,
            child: Row(
              children: [
                const SizedBox(
                  width: 25,
                ),
                nameIcon,
                const SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: 180,
                  child: Tooltip(
                    message: events[index].eventType ?? '',
                    child: Text(
                      events[index].eventType ?? '',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ))),
        // Контрагент
        DataCell(Center(child: Text(events[index].companyName ?? ''))),
        //Документ
        DataCell(TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return DocumentVersionList(
                      documentName: (events[index].attachedDocumentName ?? ''),
                      openDocumentEdit: openDocumentEdit);
                },
              );
            },
            child: SizedBox(
                width: 140,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 10,
                    ),
                    SizedBox(
                      width: 130,
                      child: Center(
                        child: Tooltip(
                          message: events[index].attachedDocumentName ?? '',
                          child: Text(
                            events[index].attachedDocumentName ?? '',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                )))),
        //Версия документа
        DataCell(SizedBox(
            width: 70,
            child: Row(
              children: [
                const SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: 45,
                  child: Center(
                    child: Tooltip(
                      message: events[index].attachedDocumentVersion ?? '',
                      child: Text(
                        events[index].attachedDocumentVersion ?? '',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ))),
        // Событие до
        DataCell(
          DropdownButtonHideUnderline(
            child: DropdownButton(
              isDense: true,
              focusNode: FocusNode(
                  canRequestFocus: false, descendantsAreFocusable: false),
              focusColor: const Color.fromRGBO(0, 0, 0, 0.0),
              hint: const Text("События до"),
              items: (events[index].prevEvent?.split(';') ?? []).map((text) {
                return eventButtonsPrevEvents(text, index);
              }).toList(),
              onChanged: (selectedValue) {
                // Обработчик изменения выбранного значения
              },
            ),
          ),
        ),
//Содержание
        DataCell(SizedBox(
            width: 180,
            child: Row(
              children: [
                SizedBox(
                  width: 180,
                  child: Center(
                    child: Tooltip(
                      message: events[index].info ?? '',
                      child: Text(
                        events[index].info ?? '',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ))),
        // Событие после
        DataCell(
          DropdownButtonHideUnderline(
            child: DropdownButton(
              isDense: true,
              focusNode: FocusNode(
                  canRequestFocus: false, descendantsAreFocusable: false),
              focusColor: const Color.fromRGBO(0, 0, 0, 0.0),
              hint: const Text("События после"),
              items: (events[index].nextEvent?.split(';') ?? []).map((text) {
                return eventButtonsNextEvents(text, index);
              }).toList(),
              onChanged: (selectedValue) {
                // Обработчик изменения выбранного значения
              },
            ),
          ),
        ),
        // Сотрудник
        DataCell(Text(events[index].creatorEmployeeName ?? '')),
        // Прочитано
        DataCell(Center(
          child: Checkbox(
              value: state.events[index].isViewed,
              onChanged: ((value) => {
                    context.read<EventTableBloc>().add(
                        EventTableChecked(state.events[index], value ?? false))
                  })),
        )),
        //Граф
        DataCell(
            const Tooltip(
              message: "Данные для графа",
              child: Center(
                  child: Icon(
                Icons.dashboard_outlined,
                color: Colors.black45,
              )),
            ), onTap: () {
          context
              .read<EventTableBloc>()
              .add(EventTableDependencyGraph(state.events[index].info ?? ""));
        })
      ],
    );
  }

  DropdownMenuItem<String> eventButtonsNextEvents(String text, int index) {
    return DropdownMenuItem(
      value: text,
      child: TextButton(
        onPressed: () {
          int focusIndex = state.filteredEvents.indexWhere((element) =>
              element.info == (text.replaceFirst(RegExp(r';'), '')));
          context
              .read<EventTableBloc>()
              .add(EventTableChangeFocus(text, isNextEvent: true));
          tableKey.currentState?.pageTo(focusIndex);
        },
        child: SizedBox(
          width: 100,
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Tooltip(
                  message: (text.replaceFirst(RegExp(r';'), '')),
                  child: Text(
                    (text.replaceFirst(RegExp(r';'), '')),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DropdownMenuItem<String> eventButtonsPrevEvents(String text, int index) {
    return DropdownMenuItem(
      value: text,
      child: TextButton(
        onPressed: () {
          int focusIndex = state.filteredEvents.indexWhere((element) =>
              element.info == (text.replaceFirst(RegExp(r';'), '')));
          context
              .read<EventTableBloc>()
              .add(EventTableChangeFocus(text, isNextEvent: true));
          tableKey.currentState?.pageTo(focusIndex);
        },
        child: SizedBox(
          width: 100,
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Tooltip(
                  message: (text.replaceFirst(RegExp(r';'), '')),
                  child: Text(
                    (text.replaceFirst(RegExp(r';'), '')),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
