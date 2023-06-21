part of 'event_table_bloc.dart';

// Класс состояния в архитектуре Flutter Bloc
enum EventTableStatus { initial, loading, success, failure }

class EventTableState extends Equatable {
  //Конструктор 
  const EventTableState({
    this.status = EventTableStatus.initial,
    this.events = const [],
    this.filteredEvents = const [],
    this.lastDeletedEvent, 
    this.focusIndex = -1,
    this.eventToFindStr = '',
    this.ascending = false,
    this.columnIndex = 0,
        this.tags = const [],
    this.tagsSelected = const [],
    this.dependencyGraphEvents = const [],
  });

  // Какие параметры хранит состояние
  final EventTableStatus status;
  final List<Event> events;
  final List<Event> filteredEvents; 
  final Event? lastDeletedEvent;
  final int focusIndex; 
  final String eventToFindStr;
  final bool ascending;
  final int columnIndex;
  final List<String> tags;
  final List<String> tagsSelected;
  final List<Event> dependencyGraphEvents;

  EventTableState copyWith({
    EventTableStatus Function()? status,
    List<Event> Function()? events,
    List<Event> Function()? filteredEvents,
    Event? Function()? lastDeletedEvent,
    int? focusIndex,
    String? eventToFindStr,
    bool? ascending,
    int? columnIndex,
        List<String>? tags,
    List<String>? tagsSelected,
    List<Event>? dependencyGraphEvents,
  }) {
    return EventTableState(
      status: status != null ? status() : this.status,
      events: events != null ? events() : this.events,
      filteredEvents: filteredEvents != null ? filteredEvents() : this.filteredEvents,
      lastDeletedEvent: lastDeletedEvent != null
          ? lastDeletedEvent()
          : this.lastDeletedEvent,
      focusIndex: focusIndex ?? this.focusIndex,
      eventToFindStr: eventToFindStr ?? this.eventToFindStr,
      ascending: ascending ?? this.ascending,
      columnIndex: columnIndex ?? this.columnIndex,
            tags:tags ?? this.tags,
      tagsSelected: tagsSelected ?? this.tagsSelected,
      dependencyGraphEvents: dependencyGraphEvents ?? this.dependencyGraphEvents,
    );
  }

  
  @override
  List<Object?> get props => [
        status,
        events,
        filteredEvents,
        lastDeletedEvent,
        focusIndex,
        eventToFindStr,
        ascending,
        columnIndex,
                tags,
        tagsSelected,
        dependencyGraphEvents,
      ];
}
