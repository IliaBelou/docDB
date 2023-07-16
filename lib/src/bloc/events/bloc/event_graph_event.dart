part of 'event_graph_bloc.dart';

abstract class EventDependencyGraphEvent extends Equatable {
  const EventDependencyGraphEvent();

  @override
  List<Object> get props => [];
}

class EventDependencyGraphInit extends EventDependencyGraphEvent {
  const EventDependencyGraphInit(this.eventInfo);

  final String eventInfo;
}

class EventDependencyGraphEventSubscription extends EventDependencyGraphEvent {
  const EventDependencyGraphEventSubscription();
}

class EventDependencyGraphUpdateDependecyGraph extends EventDependencyGraphEvent {
  const EventDependencyGraphUpdateDependecyGraph();
}





