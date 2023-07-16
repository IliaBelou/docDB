import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/src/foundation/print.dart';
import '/src/resources/local_setting.dart';

import 'package:docdb/src/models/event.dart';

import '/src/global.dart';
import '/src/resources/repository.dart';

part 'event_graph_event.dart';
part 'event_graph_state.dart';

class IndexPair {
  const IndexPair(this.parent, this.child);
  final int parent;
  final int child;
}

class EventDependencyGraphBloc
    extends Bloc<EventDependencyGraphEvent, EventDependencyGraphState> {
  EventDependencyGraphBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const EventDependencyGraphState()) {
    // Перечисляем ивенты
    on<EventDependencyGraphInit>(_onEventDependencyGraphInit);
    on<EventDependencyGraphEventSubscription>(
        _onEventDependencyGraphEventSubscription);
    on<EventDependencyGraphUpdateDependecyGraph>(
        _onEventDependencyGraphUpdateDependecyGraph);
    onCreate();
  }

  final Repository _dataRepository;

  @override
  void onEvent(EventDependencyGraphEvent event) {
    super.onEvent(event);
    debugPrint(
        "EventDependencyGraphBloc[$hashCode] event ${event.runtimeType}");
  }

  void onCreate() {
    debugPrint("EventDependencyGraphBloc[$hashCode] created");
  }

  @override
  Future<void> close() {
    debugPrint("EventDependencyGraphBloc[$hashCode] closed");
    return super.close();
  }

  FutureOr<void> _onEventDependencyGraphInit(EventDependencyGraphInit event,
      Emitter<EventDependencyGraphState> emit) async {
    emit(state.copyWith(
      selectedEvent: () => event.eventInfo,
    ));
    await getEventsDependentByEvent(event.eventInfo, emit);
    if (state.dependencyGraphPairs.isNotEmpty &&
        state.dependencyGraphEvents.isNotEmpty) {
      emit(state.copyWith(status: () => EventDependencyGraphStatus.success));
    } else {
      emit(
          state.copyWith(status: () => EventDependencyGraphStatus.noDependecy));
    }
  }

  Future<void> getEventsDependentByEvent(
      String eventName, Emitter<EventDependencyGraphState> emit) async {
    emit(state.copyWith(status: () => EventDependencyGraphStatus.loading));
    List<Event> eventsGraph;
    eventsGraph = await _dataRepository.getDependenciesTree(eventName);
    List<IndexPair> edges = [];
    int parentNode = eventsGraph.indexWhere(
        (element) => (element.prevEvent == "" || element.prevEvent == null));
    getPairs(parentNode, eventsGraph, edges);
    emit(state.copyWith(
      dependencyGraphEvents: eventsGraph,
      dependencyGraphPairs: edges,
    ));
  }

  FutureOr<void> _onEventDependencyGraphEventSubscription(
      EventDependencyGraphEventSubscription event,
      Emitter<EventDependencyGraphState> emit) async {
    await emit.forEach<RepositoryEvent>(
      _dataRepository.eventStream,
      onData: (eventName) {
        switch (eventName.eventType) {
          case RepositoryEventType.updateEventDependencyGraph:
            {
              add(const EventDependencyGraphUpdateDependecyGraph());

              return state;
            }
          default:
            return state;
        }
      },
      onError: (_, __) =>
          state.copyWith(status: () => EventDependencyGraphStatus.failure),
    );
  }

  FutureOr<void> _onEventDependencyGraphUpdateDependecyGraph(
      EventDependencyGraphUpdateDependecyGraph event,
      Emitter<EventDependencyGraphState> emit) async {
    await getEventsDependentByEvent(state.selectedEvent ?? "", emit);
    if (state.dependencyGraphPairs.isNotEmpty &&
        state.dependencyGraphEvents.isNotEmpty) {
      emit(state.copyWith(status: () => EventDependencyGraphStatus.success));
    } else {
      emit(
          state.copyWith(status: () => EventDependencyGraphStatus.noDependecy));
    }
  }
}

IndexPair? getPairs(
    int parentIndex, List<Event> events, List<IndexPair> pairs) {
  //Выход из рекурсии
  if (events[parentIndex].nextEvent == "" ||
      events[parentIndex].nextEvent == null) {
    return null;
  } else {
    List<String> childList = events[parentIndex].nextEvent!.split(';').toList();
    for (var nextEventInfo in childList) {
      if (nextEventInfo != "") {
        int childIndex =
            events.indexWhere((event) => event.info == nextEventInfo);
        pairs.add(IndexPair(parentIndex, childIndex));
        getPairs(childIndex, events, pairs);
      }
    }
  }
}
