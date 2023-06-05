import 'package:equatable/equatable.dart';

class Event extends Equatable {
  final int? eventId;
  final String? createDate;
  final String? eventType;
  final String? info;
  final String? attachedDocumentName;
  final String? attachedDocumentVersion;
  final int? nextEventId;
  final int? prevEventId;
  final String? companyName;
  final String? creatorEmployeeName;
  final String viewedByEmployee;
  final bool isViewed;

  const Event(
      {required this.eventId,
      required this.createDate,
      required this.eventType,
      required this.info,
      required this.attachedDocumentName,
      required this.attachedDocumentVersion,
      required this.nextEventId,
      required this.prevEventId,
      required this.companyName,
      required this.creatorEmployeeName,
      this.viewedByEmployee = "",
      this.isViewed = false});

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
        eventId: map['event_id'],
        createDate: map['create_date'],
        eventType: map['event_type'],
        info: map['info'],
        attachedDocumentName: map['attached_document_name'],
        attachedDocumentVersion: map['attached_document_version'],
        nextEventId: map['next_event_id'],
        prevEventId: map['prev_event_id'],
        companyName: map['company_name'],
        creatorEmployeeName: map['creator_employee_id'],
        viewedByEmployee: map['viewedBy'] ?? "",);
  }

  Event copyWith({
    int? eventId,
    String? createDate,
    String? eventType,
    String? info,
    String? attachedDocumentName,
    String? attachedDocumentVersion,
    int? nextEventId,
    int? prevEventId,
    String? companyName,
    String? creatorEmployeeName,
    String? viewedByEmployee,
    bool? isViewed,
  }) =>
      Event(
        eventId: eventId ?? this.eventId,
        createDate: createDate ?? this.createDate,
        eventType: eventType ?? this.eventType,
        info: info ?? this.info,
        attachedDocumentName: attachedDocumentName ?? this.attachedDocumentName,
        attachedDocumentVersion:
            attachedDocumentVersion ?? this.attachedDocumentVersion,
        nextEventId: nextEventId ?? this.nextEventId,
        prevEventId: prevEventId ?? this.prevEventId,
        companyName: companyName ?? this.companyName,
        creatorEmployeeName: creatorEmployeeName ?? this.creatorEmployeeName,
        viewedByEmployee: viewedByEmployee ?? this.viewedByEmployee,
        isViewed: isViewed ?? this.isViewed,
      );

  @override
  List<Object?> get props => [
        eventId,
        createDate,
        eventType,
        info,
        attachedDocumentName,
        attachedDocumentVersion,
        nextEventId,
        prevEventId,
        companyName,
        creatorEmployeeName,
        viewedByEmployee,
        isViewed
      ];
}

class EventType extends Equatable {

  final int? eventTypeId;
  final String? eventName;

  const EventType(
      {required this.eventTypeId, required this.eventName});

  factory EventType.fromMap(Map<String, dynamic> map) {
    return EventType(
        eventTypeId: map['eventtype_id'],
        eventName: map['eventname'],
        );
  }

  EventType copyWith({int? eventTypeId, String? eventName}) =>
      EventType(
        eventTypeId: eventTypeId ?? this.eventTypeId,
        eventName: eventName ?? this.eventName,
      );

  @override
  List<Object?> get props => [eventTypeId, eventName];
}
