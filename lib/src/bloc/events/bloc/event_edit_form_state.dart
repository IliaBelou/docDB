part of 'event_edit_form_bloc.dart';

enum EventEditFormStatus { initial, eventAdd, sending, success, failure }

// abstract class EventEditFormState extends Equatable {
//   const EventEditFormState();

//   @override
//   List<Object> get props => [];
// }

// class EventEditFormInitial extends EventEditFormState {}
class EventEditFormState extends Equatable {
  const EventEditFormState({
    this.status = EventEditFormStatus.initial,
    this.event = const Event(
      eventId: 0,
      attachedDocumentName: '',
      attachedDocumentVersion: '',
      companyName: '',
      createDate: '',
      creatorEmployeeName: '',
      eventType: '',
      info: '',
      nextEvent: '',
      prevEvent: '',
    ),
    this.eventTypeOptions = const [],
    this.attachedDocumentNameOptions = const [],
    this.attachedDocumentVersionOptions = const [],
    this.prevEventIdOptions = const [],
    this.companyNameOptions = const [],
    this.canCreateEvent = false,
    this.attachedNameFromExternal = false,
  });

  // Какие параметры хранит состояние
  final EventEditFormStatus status;
  final Event event;
  final List<String> eventTypeOptions;
  final List<String> attachedDocumentNameOptions;
  final List<String> attachedDocumentVersionOptions;
  final List<String> prevEventIdOptions;
  final List<String> companyNameOptions;
  final bool canCreateEvent;
  final bool attachedNameFromExternal;

  EventEditFormState copyWith({
    EventEditFormStatus Function()? status,
    Event Function()? event,
    List<String> Function()? eventTypeOptions,
    List<String> Function()? attachedDocumentNameOptions,
    List<String> Function()? attachedDocumentVersionOptions,
    List<String> Function()? prevEventIdOptions,
    List<String> Function()? companyNameOptions,
    bool Function()? canCreateEvent,
    bool Function()? attachedNameFromExternal,
  }) {
    return EventEditFormState(
        status: status != null ? status() : this.status,
        event: event != null ? event() : this.event,
        eventTypeOptions: eventTypeOptions != null
            ? eventTypeOptions()
            : this.eventTypeOptions,
        attachedDocumentNameOptions: attachedDocumentNameOptions != null
            ? attachedDocumentNameOptions()
            : this.attachedDocumentNameOptions,
        attachedDocumentVersionOptions: attachedDocumentVersionOptions != null
            ? attachedDocumentVersionOptions()
            : this.attachedDocumentVersionOptions,
        prevEventIdOptions: prevEventIdOptions != null
            ? prevEventIdOptions()
            : this.prevEventIdOptions,
        companyNameOptions: companyNameOptions != null
            ? companyNameOptions()
            : this.companyNameOptions,
        canCreateEvent: canCreateEvent != null
            ? canCreateEvent()
            : this.canCreateEvent,
            attachedNameFromExternal: attachedNameFromExternal != null
            ? attachedNameFromExternal()
            : this.attachedNameFromExternal);
  }

  @override
  List<Object?> get props => [
        status,
        event,
        eventTypeOptions,
        attachedDocumentNameOptions,
        attachedDocumentVersionOptions,
        prevEventIdOptions,
        companyNameOptions,
        canCreateEvent,
        attachedNameFromExternal
      ];
}
