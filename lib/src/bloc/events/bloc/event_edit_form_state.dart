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
      nextEventId: 0,
      prevEventId: 0,
    ),
    this.eventTypeOptions = const [],
    this.attachedDocumentNameOptions = const [],
    this.attachedDocumentVersionOptions = const [],
    this.prevEventIdOptions = const [],
    this.companyNameOptions = const [],
  });

  // Какие параметры хранит состояние
  final EventEditFormStatus status;
  final Event event;
  final List<String> eventTypeOptions;
  final List<String> attachedDocumentNameOptions;
  final List<String> attachedDocumentVersionOptions;
  final List<String> prevEventIdOptions;
  final List<String> companyNameOptions;

  EventEditFormState copyWith({
    EventEditFormStatus Function()? status,
    Event Function()? event,
    List<String> Function()? eventTypeOptions,
    List<String> Function()? attachedDocumentNameOptions,
    List<String> Function()? attachedDocumentVersionOptions,
    List<String> Function()? prevEventIdOptions,
    List<String> Function()? companyNameOptions,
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
            : this.attachedDocumentNameOptions,
        prevEventIdOptions: prevEventIdOptions != null
            ? prevEventIdOptions()
            : this.attachedDocumentNameOptions,
        companyNameOptions: companyNameOptions != null
            ? companyNameOptions()
            : this.attachedDocumentNameOptions);
  }

  @override
  List<Object?> get props => [
        status,
        event,
        eventTypeOptions,
        attachedDocumentNameOptions,
        attachedDocumentVersionOptions,
        prevEventIdOptions,
        companyNameOptions
      ];
}
