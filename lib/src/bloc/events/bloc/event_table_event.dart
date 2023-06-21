part of 'event_table_bloc.dart';

abstract class EventTableEvent extends Equatable {
  const EventTableEvent();

  @override
  List<Object> get props => [];
}

class EventTableGetUpdateAllEventSubscription extends EventTableEvent {
  const EventTableGetUpdateAllEventSubscription();
}

class EventTableGetAllEventsRequested extends EventTableEvent {
  const EventTableGetAllEventsRequested();
}

class EventTableChangeEventToFindStr extends EventTableEvent {
  const EventTableChangeEventToFindStr(this.eventToFindStr);

  final String eventToFindStr;
}

class EventTableFilter extends EventTableEvent {
  const EventTableFilter();
}

class EventTableSort extends EventTableEvent {
  const EventTableSort(this.columnIndex,this.ascending);

  final int columnIndex;
  final bool ascending;
}

class EventTableDeleted extends EventTableEvent {
  const EventTableDeleted(this.eventToDelete);

  final Event eventToDelete;
}

class EventTableChecked extends EventTableEvent {
  const EventTableChecked(this.eventToModify,this.checkStatus);

  final Event eventToModify;
  final bool checkStatus;
}

class EventTableChangeSelectedTags extends EventTableEvent {
  const EventTableChangeSelectedTags(this.tagsSelected);

  final List<String> tagsSelected;
}

class EventTableChangeFocus extends EventTableEvent {
  const EventTableChangeFocus(this.eventInfo,{this.isNextEvent = false});

  final String eventInfo;
  final bool isNextEvent;
}

class EventTableDependencyGraph extends EventTableEvent {
  const EventTableDependencyGraph(this.eventInfo);

  final String eventInfo;
}

