part of 'event_graph_bloc.dart';

// Класс состояния в архитектуре Flutter Bloc
enum EventDependencyGraphStatus { initial, loading, success, failure, noDependecy }

class EventDependencyGraphState extends Equatable {
  //Конструктор 
  const EventDependencyGraphState({
    this.status = EventDependencyGraphStatus.initial,
    this.selectedEvent, 
    this.dependencyGraphEvents = const [],
    this.dependencyGraphPairs = const [],
  });

  // Какие параметры хранит состояние
  final EventDependencyGraphStatus status;
  final String? selectedEvent;
  final List<Event> dependencyGraphEvents;
  final List<IndexPair> dependencyGraphPairs;

  EventDependencyGraphState copyWith({
    EventDependencyGraphStatus Function()? status,
    String? Function()? selectedEvent,
    List<Event>? dependencyGraphEvents,
    List<IndexPair>? dependencyGraphPairs,
  }) {
    return EventDependencyGraphState(
      status: status != null ? status() : this.status,
      selectedEvent: selectedEvent != null
          ? selectedEvent()
          : this.selectedEvent,
      dependencyGraphEvents: dependencyGraphEvents ?? this.dependencyGraphEvents,
      dependencyGraphPairs: dependencyGraphPairs ?? this.dependencyGraphPairs,
    );
  }

  
  @override
  List<Object?> get props => [
        status,
        selectedEvent,
        dependencyGraphEvents,
        dependencyGraphPairs,
      ];
}
