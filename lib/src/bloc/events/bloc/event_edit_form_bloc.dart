import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:docdb/src/models/event.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:docdb/src/models/company.dart';
import '/src/resources/repository.dart';
import '/src/global.dart';
import 'package:intl/intl.dart';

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
    on<EventEditFormAddEventSubscription>(_onEventEditFormAddEventSubscription);
    on<EventEditFormValidate>(_onEventEditFormValidate);
    on<EventEditFormNotationChanged>(_onEventEditFormNotationChanged);
    on<EventEditFormAttachedDocumentExternalFlag>(
        _onEventEditFormAttachedDocumentExternalFlag);
    onCreate();
  }

  final Repository _dataRepository;

  @override
  void onEvent(EventEditFormEvent event) {
    super.onEvent(event);
    debugPrint("EventEditFormBloc[$hashCode] event ${event.runtimeType}");
  }

  void onCreate() {
    debugPrint("EventEditFormBloc[$hashCode] created");
  }

  @override
  Future<void> close() {
    debugPrint("EventEditFormBloc[$hashCode] closed");
    return super.close();
  }

  FutureOr<void> _onEventEditFormAddEventSubscription(
      EventEditFormAddEventSubscription event,
      Emitter<EventEditFormState> emit) async {
    await emit.forEach<RepositoryEvent>(
      _dataRepository.eventStream,
      onData: (event) {
        switch (event.eventType) {
          case RepositoryEventType.addEventFromDocCreated:
            {
              add(EventEditFormAttachedDocumentNameChanged(
                  event.docPayload!.name ?? "", true));
              return state;
            }
          default:
            return state;
        }
      },
      onError: (_, __) => state.copyWith(),
    );
  }

  FutureOr<void> _onEventEditFormAddEvent(
      EventEditFormAddEvent event, Emitter<EventEditFormState> emit) async {
    if (state.status == EventEditFormStatus.initial) {
      emit(state.copyWith(
        status: () => EventEditFormStatus.sending,
      ));
      final regex = RegExp(r'^\[\s*(.+?)\]\s');
      final match = regex.firstMatch(state.event.info ?? "");
      if (match != null && match.groupCount > 0) {
        if (!await _dataRepository
            .checkEventFilterExist(match.group(1) ?? "")) {
          _dataRepository.addEventFilter(match.group(1) ?? "");
        }
      }

      await _dataRepository
          .addEvent(state.event)
          .whenComplete(() => {
                emit(state.copyWith(
                  status: () => EventEditFormStatus.success,
                ))
              })
          .onError((error, stackTrace) => emit(state.copyWith(
                status: () => EventEditFormStatus.failure,
              )));
      //Обновляем предыдущее событие, если оно было указано.
      if (state.event.prevEvent != "") {
        Event eventToUpdate =
            await _dataRepository.getEvent(eventInfo: state.event.prevEvent);
        await _dataRepository
            .updateEvent(eventToUpdate.copyWith(
                nextEvent: '${eventToUpdate.nextEvent};${state.event.info}'))
            .whenComplete(() => emit(state.copyWith(
                  status: () => EventEditFormStatus.success,
                )))
            .onError((error, stackTrace) => emit(state.copyWith(
                  status: () => EventEditFormStatus.failure,
                )));
      }
      _dataRepository.addEventToBus(const RepositoryEvent(
          eventType: RepositoryEventType.updateEventsEvent));
      _dataRepository.addEventToBus(const RepositoryEvent(
          eventType: RepositoryEventType.updateEventDependencyGraph));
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
    if (event.external == true) {
      add(const EventEditFormAttachedDocumentExternalFlag(true));
    }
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
    emit(state.copyWith(
      event: () => state.event.copyWith(companyName: event.company),
    ));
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
    emit(state.copyWith(
      event: () => state.event.copyWith(eventType: event.eventType),
    ));
  }

  FutureOr<void> _onEventEditFormInfoChanged(
      EventEditFormInfoChanged event, Emitter<EventEditFormState> emit) {
    emit(state.copyWith(
      event: () => state.event.copyWith(info: event.info),
    ));
  }

  FutureOr<void> _onEventEditFormInit(
      EventEditFormInit event, Emitter<EventEditFormState> emit) async {
    // Список типов событий из репозитория
    List<EventType> eventTypes = await _dataRepository.getEventTypes();
    // Список компания из репозитория
    List<Company> companies = await _dataRepository.getCompanies();
    // Формируем список опций при всплывающем списке выбора типов событий в форме
    List<String> eventTypeOptionsNewValue = [];
    for (var eventType in eventTypes) {
      eventTypeOptionsNewValue.add(eventType.eventName ?? '');
    }
    // Формируем список опций при всплывающем списке выбора компаний в форме
    List<String> companyNameOptionsNewValue = [];
    for (var company in companies) {
      companyNameOptionsNewValue.add(company.companyName ?? '');
    }
    // Инициализуем bloc (приводим все значения состояния в исходный вид)
    emit(const EventEditFormState());
    // Инициализурем bloc новыми значениями
    emit(state.copyWith(
      event: () => state.event.copyWith(
          eventType: eventTypeOptionsNewValue.first,
          companyName: companyNameOptionsNewValue.first,
          creatorEmployeeName: event.creatorEmployee,
          createDate:
              DateFormat(config.dateAndTimeFormat).format(DateTime.now()),
          prevEvent: event.prevEvent),
    ));
    emit(state.copyWith(
        eventTypeOptions: () => eventTypeOptionsNewValue,
        companyNameOptions: () => companyNameOptionsNewValue));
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
          event: () =>
              state.event.copyWith(prevEvent: filteredByInfoEvent.first.info),
          prevEventIdOptions: () => prevEventIdOptionsNewValue));
    } else {
      emit(
          state.copyWith(prevEventIdOptions: () => prevEventIdOptionsNewValue));
    }
  }

  FutureOr<void> _onEventEditFormValidate(
      EventEditFormValidate event, Emitter<EventEditFormState> emit) async {
    if (!await _dataRepository.checkEventExist(state.event.info ?? "")) {
      if (state.event.info != null && state.event.info != "") {
        emit(state.copyWith(canCreateEvent: () => true));
      }
    }
  }

  FutureOr<void> _onEventEditFormNotationChanged(
      EventEditFormNotationChanged event, Emitter<EventEditFormState> emit) {
    emit(state.copyWith(
      event: () => state.event.copyWith(notation: event.notation),
    ));
  }

  FutureOr<void> _onEventEditFormAttachedDocumentExternalFlag(
      EventEditFormAttachedDocumentExternalFlag event,
      Emitter<EventEditFormState> emit) {
    emit(state.copyWith(
      attachedNameFromExternal: (() => event.external),
    ));
  }
}
