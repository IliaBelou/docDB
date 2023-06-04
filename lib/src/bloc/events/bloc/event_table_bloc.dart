import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/event.dart';
import 'package:equatable/equatable.dart';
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
  }

  final Repository _dataRepository;

  FutureOr<void> _onEventTableGetAllEventsRequested(
      EventTableGetAllEventsRequested event,
      Emitter<EventTableState> emit) async {
    await updateEvents(emit);
  }

  Future<void> updateEvents(Emitter<EventTableState> emit) async {
    emit(state.copyWith(status: () => EventTableStatus.loading));
    List<Event> eventsModel = await _dataRepository.getAllEvents();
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
  return events.where((item) => item.info!.contains(strToFilter)).toList();
}
