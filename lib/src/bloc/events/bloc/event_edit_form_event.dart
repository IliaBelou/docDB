part of 'event_edit_form_bloc.dart';

abstract class EventEditFormEvent extends Equatable {
  const EventEditFormEvent();

  @override
  List<Object> get props => [];
}



class EventEditFormAddEvent extends EventEditFormEvent {
  const EventEditFormAddEvent();

}

class EventEditFormEventCreateDateChanged extends EventEditFormEvent {
  const EventEditFormEventCreateDateChanged(this.createDate);

  final String createDate;

  @override
  List<Object> get props => [createDate];
}

class EventEditFormAddEventSubscription extends EventEditFormEvent {
  const EventEditFormAddEventSubscription();
}

class EventEditFormEventTypeChanged extends EventEditFormEvent {
  const EventEditFormEventTypeChanged(this.eventType);

  final String eventType;

  @override
  List<Object> get props => [eventType];
}

class EventEditFormCompanyChanged extends EventEditFormEvent {
  const EventEditFormCompanyChanged(this.company);

  final String company;

  @override
  List<Object> get props => [company];
}

class EventEditFormAttachedDocumentNameChanged extends EventEditFormEvent {
  const EventEditFormAttachedDocumentNameChanged(this.attachedDocumentName,this.external);

  final String attachedDocumentName;
  final bool external;

  @override
  List<Object> get props => [attachedDocumentName];
}

class EventEditFormAttachedDocumentVersionChanged extends EventEditFormEvent {
  const EventEditFormAttachedDocumentVersionChanged(this.attachedDocumentVersion,this.external);

  final String attachedDocumentVersion;
  final bool external;

  @override
  List<Object> get props => [attachedDocumentVersion];
}

class EventEditFormPrevEventIdChanged extends EventEditFormEvent {
  const EventEditFormPrevEventIdChanged(this.prevEventId);

  final String prevEventId;

  @override
  List<Object> get props => [prevEventId];
}

class EventEditFormInfoChanged extends EventEditFormEvent {
  const EventEditFormInfoChanged(this.info);

  final String info;

  @override
  List<Object> get props => [info];
}

class EventEditFormCreatorEmployeeChanged extends EventEditFormEvent {
  const EventEditFormCreatorEmployeeChanged(this.creatorEmployee);

  final String creatorEmployee;

  @override
  List<Object> get props => [creatorEmployee];
}


class EventEditFormInit extends EventEditFormEvent {
  const EventEditFormInit(this.createDate,this.creatorEmployee,this.prevEvent);

  final String createDate;
  final String creatorEmployee;
  final String prevEvent;
}

class EventEditFormValidate extends EventEditFormEvent {
  const EventEditFormValidate();

}

class EventEditFormNotationChanged extends EventEditFormEvent {
  const EventEditFormNotationChanged(this.notation);

  final String notation;

  @override
  List<Object> get props => [notation];
}

class EventEditFormAttachedDocumentExternalFlag extends EventEditFormEvent {
  const EventEditFormAttachedDocumentExternalFlag(this.external);

  final bool external;

  @override
  List<Object> get props => [external];
}


