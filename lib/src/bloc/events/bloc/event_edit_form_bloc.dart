import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:docdb/src/models/event.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:docdb/src/models/company.dart';
import '/src/resources/repository.dart';

part 'event_edit_form_event.dart';
part 'event_edit_form_state.dart';

class EventEditFormBloc extends Bloc<EventEditFormEvent, EventEditFormState> {
  EventEditFormBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const EventEditFormState()) {
    // Перечисляем ивенты
    on<EventEditFormAddEvent>(_onEventEditFormAddEvent);
    on<EventEditFormAttachedDocumentNameChanged>(
        _onEventEditFormAttachedDocumentNameChanged);
    on<EventEditFormAttachedDocumentVersionChanged>(
        _onEventEditFormAttachedDocumentVersionChanged);
    on<EventEditFormCompanyChanged>(_onEventEditFormCompanyChanged);
    on<EventEditFormCreatorEmployeeChanged>(
        _onEventEditFormCreatorEmployeeChanged);
    on<EventEditFormEventCreateDateChanged>(
        _onEventEditFormEventCreateDateChanged);
    on<EventEditFormEventTypeChanged>(_onEventEditFormEventTypeChanged);
    on<EventEditFormInfoChanged>(_onEventEditFormInfoChanged);
    on<EventEditFormInit>(_onEventEditFormInit);
    on<EventEditFormPrevEventIdChanged>(_onEventEditFormPrevEventIdChanged);

  }
  final Repository _dataRepository;

  FutureOr<void> _onEventEditFormAddEvent(
      EventEditFormAddEvent event, Emitter<EventEditFormState> emit) async {
    if (state.status == EventEditFormStatus.initial) {
      emit(state.copyWith(
        status: () => EventEditFormStatus.sending,
      ));
      await _dataRepository
          .addEvent(state.event)
          .whenComplete(() => emit(state.copyWith(
                status: () => EventEditFormStatus.success,
              )))
          .onError((error, stackTrace) => emit(state.copyWith(
                status: () => EventEditFormStatus.failure,
              )));
      _dataRepository.addEventToBus(RepositoryEvent.updateDocsEvent);
    }
  }

  FutureOr<void> _onEventEditFormAttachedDocumentNameChanged(
      EventEditFormAttachedDocumentNameChanged event,
      Emitter<EventEditFormState> emit) async {
    List<Document> filteredByNameDocuments = await _dataRepository.getDocuments(
        byNameContainsString: event.attachedDocumentName);
    List<String> attachedDocumentNameOptionsNewValue = [];
    for (var doc in filteredByNameDocuments) {
      attachedDocumentNameOptionsNewValue.add(doc.name ?? '');
    }
    emit(state.copyWith(
        event: () => state.event
            .copyWith(attachedDocumentName: event.attachedDocumentName),
        attachedDocumentNameOptions: () =>
            attachedDocumentNameOptionsNewValue));
  }

  FutureOr<void> _onEventEditFormAttachedDocumentVersionChanged(
      EventEditFormAttachedDocumentVersionChanged event,
      Emitter<EventEditFormState> emit) async {
    if (await _dataRepository
        .checkDocumentExist(state.event.attachedDocumentName ?? '')) {
      List<DocumentVersion> filteredByDocVersion = await _dataRepository
          .getDocumentVersions(state.event.attachedDocumentName ?? '',
              byNameContainsString: event.attachedDocumentVersion);
      List<String> attachedDocumentVersionOptionsNewValue = [];
      for (var docVersion in filteredByDocVersion) {
        attachedDocumentVersionOptionsNewValue.add(docVersion.version ?? '');
      }
      emit(state.copyWith(
          event: () => state.event
              .copyWith(attachedDocumentVersion: event.attachedDocumentVersion),
          attachedDocumentVersionOptions: () =>
              attachedDocumentVersionOptionsNewValue));
    } else {
      emit(state.copyWith(
        event: () => state.event
            .copyWith(attachedDocumentVersion: event.attachedDocumentVersion),
      ));
    }
  }

  FutureOr<void> _onEventEditFormCompanyChanged(
      EventEditFormCompanyChanged event,
      Emitter<EventEditFormState> emit) async {
    List<Company> filteredByNameCompany = await _dataRepository.getCompanies(
        byCompanyContainsString: event.company);
    List<String> companyNameOptionsNewValue = [];
    for (var company in filteredByNameCompany) {
      companyNameOptionsNewValue.add(company.companyName ?? '');
    }
    emit(state.copyWith(
        event: () => state.event.copyWith(companyName: event.company),
        companyNameOptions: () => companyNameOptionsNewValue));
  }

  FutureOr<void> _onEventEditFormCreatorEmployeeChanged(
      EventEditFormCreatorEmployeeChanged event,
      Emitter<EventEditFormState> emit) {
    emit(state.copyWith(
      event: () =>
          state.event.copyWith(creatorEmployeeName: event.creatorEmployee),
    ));
  }

  FutureOr<void> _onEventEditFormEventCreateDateChanged(
      EventEditFormEventCreateDateChanged event,
      Emitter<EventEditFormState> emit) {
    emit(state.copyWith(
      event: () => state.event.copyWith(createDate: event.createDate),
    ));
  }

  FutureOr<void> _onEventEditFormEventTypeChanged(
      EventEditFormEventTypeChanged event,
      Emitter<EventEditFormState> emit) async {
    List<EventType> filteredByNameEventType = await _dataRepository
        .getEventTypes(byEventTypeContainsString: event.eventType);
    List<String> eventTypeOptionsNewValue = [];
    for (var eventType in filteredByNameEventType) {
      eventTypeOptionsNewValue.add(eventType.eventName ?? '');
    }
    emit(state.copyWith(
        event: () => state.event.copyWith(eventType: event.eventType),
        eventTypeOptions: () => eventTypeOptionsNewValue));
  }

  FutureOr<void> _onEventEditFormInfoChanged(
      EventEditFormInfoChanged event, Emitter<EventEditFormState> emit) {
    emit(state.copyWith(
      event: () => state.event.copyWith(info: event.info),
    ));
  }

  FutureOr<void> _onEventEditFormInit(
      EventEditFormInit event, Emitter<EventEditFormState> emit) {
    emit(const EventEditFormState());
  }

  FutureOr<void> _onEventEditFormPrevEventIdChanged(
      EventEditFormPrevEventIdChanged event,
      Emitter<EventEditFormState> emit) async {
    List<Event> filteredByInfoEvent = await _dataRepository.getEvents(
        byInfoContainsString: event.prevEventId);
    List<String> prevEventIdOptionsNewValue = [];
    for (var event in filteredByInfoEvent) {
      prevEventIdOptionsNewValue.add(event.info ?? '');
    }
    if (filteredByInfoEvent.length == 1) {
      emit(state.copyWith(
          event: () => state.event
              .copyWith(prevEventId: filteredByInfoEvent.first.eventId),
          prevEventIdOptions: () => prevEventIdOptionsNewValue));
    } else {
      emit(
          state.copyWith(prevEventIdOptions: () => prevEventIdOptionsNewValue));
    }
  }
}
