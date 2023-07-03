import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/print.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/local_setting.dart';

import 'package:docdb/src/models/event.dart';

import '/src/global.dart';
import '/src/resources/repository.dart';

part 'event_table_event.dart';
part 'event_table_state.dart';

class EventTableBloc extends Bloc<EventTableEvent, EventTableState> {
  EventTableBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const EventTableState()) {
    // Перечисляем ивенты
    on<EventTableGetUpdateAllEventSubscription>(
        _onEventTableGetUpdateAllEventSubscription);
    on<EventTableGetAllEventsRequested>(_onEventTableGetAllEventsRequested);
    on<EventTableChangeEventToFindStr>(_onEventTableChangeEventToFindStr);
    on<EventTableFilter>(_onEventTableFilter);
    on<EventTableSort>(_onEventTableSort);
    on<EventTableDeleted>(_onEventTableDeleted);
    on<EventTableChecked>(_onEventTableChecked);
    on<EventTableChangeSelectedTags>(_onEventTableChangeSelectedTags);
    on<EventTableChangeFocus>(_onEventTableChangeFocus);
    on<EventTableDependencyGraph>(_onEventTableDependencyGraph);
    onCreate();
  }

  final Repository _dataRepository;

   @override
  void onEvent(EventTableEvent event) {
    super.onEvent(event);
    debugPrint("EventTableBloc[$hashCode] event ${event.runtimeType}");
  }

  void onCreate() {
    debugPrint("EventTableBloc[$hashCode] created");
  }

   @override
  Future<void> close() {
    debugPrint("EventTableBloc[$hashCode] closed");
    return super.close();
  }

  FutureOr<void> _onEventTableGetAllEventsRequested(
      EventTableGetAllEventsRequested event,
      Emitter<EventTableState> emit) async {
    //await updateEvents(emit);
    await updateTags(emit);
    await updateEventsWithoutLoading(emit);
  }

  Future<void> updateTags(Emitter<EventTableState> emit) async {
    List<String> tags = await _dataRepository.getEventTags();
    List<String>? selectedTagsMemory =
        await _dataRepository.loadSelectedEventTableTags();
    emit(state.copyWith(tags: tags, tagsSelected: selectedTagsMemory));
  }

  Future<void> updateEvents(Emitter<EventTableState> emit) async {
    emit(state.copyWith(status: () => EventTableStatus.loading));
    List<Event> eventsModel = await _dataRepository.getEvents(
        byEventNotCheckedByUser: config.lastLoginName,
        byTags: state.tagsSelected);
    for (int index = 0; index < eventsModel.length; index++) {
      if (eventsModel[index]
          .viewedByEmployee
          .contains(config.lastLoginName ?? "testUser")) {
        eventsModel[index] = eventsModel[index].copyWith(isViewed: true);
      }
    }
    List<Event> sortedEvents = eventsModel;
    sortEvents(sortedEvents, !state.ascending, state.columnIndex);
    emit(state.copyWith(
      events: () => eventsModel,
      filteredEvents: () => filterEvents(sortedEvents, state.eventToFindStr),
      status: () => EventTableStatus.success,
    ));
  }

  Future<void> updateEventsWithoutLoading(Emitter<EventTableState> emit) async {
    SortParameters sortParameters = await _dataRepository.loadSortParametersEventTable();
        emit(state.copyWith(
      ascending: sortParameters.ascending,
      columnIndex: sortParameters.columnIndex
    ));
    List<Event> eventsModel = await _dataRepository.getEvents(
        byEventNotCheckedByUser: config.lastLoginName,
        byTags: state.tagsSelected);
    for (int index = 0; index < eventsModel.length; index++) {
      if (eventsModel[index]
          .viewedByEmployee
          .contains(config.lastLoginName ?? "testUser")) {
        eventsModel[index] = eventsModel[index].copyWith(isViewed: true);
      }
    }
    List<Event> sortedEvents = eventsModel;
    sortEvents(sortedEvents, !state.ascending, state.columnIndex);
    emit(state.copyWith(
      events: () => eventsModel,
      filteredEvents: () => filterEvents(sortedEvents, state.eventToFindStr),
      status: () => EventTableStatus.success,
    ));
  }

  FutureOr<void> _onEventTableGetUpdateAllEventSubscription(
      EventTableGetUpdateAllEventSubscription event,
      Emitter<EventTableState> emit) async {
    await emit.forEach<RepositoryEvent>(
      _dataRepository.eventStream,
      onData: (eventName) {
        switch (eventName.eventType) {
          case RepositoryEventType.updateEventsEvent:
            {
              add(const EventTableGetAllEventsRequested());
              return state;
            }
          default:
            return state;
        }
      },
      onError: (_, __) =>
          state.copyWith(status: () => EventTableStatus.failure),
    );
  }

  FutureOr<void> _onEventTableChangeEventToFindStr(
      EventTableChangeEventToFindStr event, Emitter<EventTableState> emit) {
    emit(state.copyWith(
      eventToFindStr: event.eventToFindStr,
    ));
  }

  FutureOr<void> _onEventTableFilter(
      EventTableFilter event, Emitter<EventTableState> emit) {
    emit(state.copyWith(
      filteredEvents: () => filterEvents(state.events, state.eventToFindStr),
    ));
  }

  FutureOr<void> _onEventTableSort(
      EventTableSort event, Emitter<EventTableState> emit) {
        _dataRepository.saveSortParametersEventTable(SortParameters(event.ascending, event.columnIndex));
    
    List<Event> sortedEvents = List.from(state.filteredEvents);
    sortEvents(sortedEvents, state.ascending, state.columnIndex);
    emit(state.copyWith(
        filteredEvents: () => sortedEvents,
        ascending: event.ascending,
        columnIndex: event.columnIndex));
  }

  FutureOr<void> _onEventTableDeleted(
      EventTableDeleted event, Emitter<EventTableState> emit) async {
    await _dataRepository.deleteEvent(event.eventToDelete.eventId ?? 0);
    await updateEvents(emit);
  }

  FutureOr<void> _onEventTableChecked(
      EventTableChecked event, Emitter<EventTableState> emit) async {
    // Стобец viewedByEmployee хранит пользователей , кто отметил данное событие как просмотренное.
    // Формат Пользователь1;Пользователь2
    Event eventFromDB = await _dataRepository.getEvent(
        eventId: event.eventToModify.eventId ?? 0);
    if (event.checkStatus == true &&
        !eventFromDB.viewedByEmployee
            .split(';')
            .contains(config.lastLoginName)) {
      Event eventToDB = eventFromDB.copyWith(
          viewedByEmployee:
              ('${eventFromDB.viewedByEmployee};${config.lastLoginName!}'));
      await _dataRepository.updateEvent(eventToDB);
      await updateEventsWithoutLoading(emit);
    } else if (event.checkStatus == false &&
        eventFromDB.viewedByEmployee
            .split(';')
            .contains(config.lastLoginName)) {
      Event eventToDB = eventFromDB.copyWith(
          viewedByEmployee: (eventFromDB.viewedByEmployee
              .replaceAll(';${config.lastLoginName!}', "")));
      await _dataRepository.updateEvent(eventToDB);
      await updateEventsWithoutLoading(emit);
    }
  }

  FutureOr<void> _onEventTableChangeSelectedTags(
      EventTableChangeSelectedTags event, Emitter<EventTableState> emit) {
    _dataRepository.saveSelectedEventTableTags(event.tagsSelected);
    emit(state.copyWith(
      tagsSelected: event.tagsSelected,
    ));
  }

  FutureOr<void> _onEventTableChangeFocus(
      EventTableChangeFocus event, Emitter<EventTableState> emit) {
    int focusIndex = 1;
    if (event.isNextEvent == false) {
      focusIndex = state.filteredEvents.indexWhere((element) =>
          element.info ==
          (event.eventInfo));
    } else {
      focusIndex = state.filteredEvents.indexWhere((element) =>
          element.info ==
          (event.eventInfo));
    }
    emit(state.copyWith(
      focusIndex: focusIndex,
    ));
  }

  FutureOr<void> _onEventTableDependencyGraph(EventTableDependencyGraph event, Emitter<EventTableState> emit) async {
   List<Event> eventsGraph;
   eventsGraph = await _dataRepository.getDependenciesTree(event.eventInfo);
   emit(state.copyWith(
      dependencyGraphEvents: eventsGraph,
    ));

  }
}

void sortEvents(List<Event> eventsSorted, bool ascending, int columnIndex) {
  switch (columnIndex) {
    // колонка номер
    case 0:
      if (ascending) {
        eventsSorted.sort((a, b) => (a.eventId ?? 0).compareTo(b.eventId ?? 0));
      } else {
        eventsSorted
            .sort((a, b) => -(a.eventId ?? 0).compareTo(b.eventId ?? 0));
      }
      break;
    // колонка дата
    case 1:
      if (ascending) {
        eventsSorted.sort(
            (a, b) => (a.createDate ?? ' ').compareTo(b.createDate ?? ''));
      } else {
        eventsSorted.sort(
            (a, b) => -(a.createDate ?? ' ').compareTo(b.createDate ?? ''));
      }
      break;
    // колонка Тип события
    case 2:
      if (ascending) {
        eventsSorted
            .sort((a, b) => (a.eventType ?? ' ').compareTo(b.eventType ?? ''));
      } else {
        eventsSorted
            .sort((a, b) => -(a.eventType ?? ' ').compareTo(b.eventType ?? ''));
      }
      break;
    // Контрагент
    case 3:
      if (ascending) {
        eventsSorted.sort(
            (a, b) => (a.companyName ?? ' ').compareTo(b.companyName ?? ''));
      } else {
        eventsSorted.sort(
            (a, b) => -(a.companyName ?? ' ').compareTo(b.companyName ?? ''));
      }
      break;
  }
}

List<Event> filterEvents(List<Event> events, String strToFilter) {
  return events
      .where((item) =>
          (item.info!.contains(strToFilter)) ||
          item.attachedDocumentName!.contains(strToFilter))
      .toList();
}
