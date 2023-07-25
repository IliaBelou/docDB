import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:docdb/src/models/event.dart';
import 'package:docdb/src/models/company.dart';
import '/src/resources/repository.dart';
import 'package:flutter/src/foundation/print.dart';

part 'document_edit_form_event.dart';
part 'document_edit_form_state.dart';

class DocumentEditFormBloc
    extends Bloc<DocumentEditFormEvent, DocumentEditFormState> {
  DocumentEditFormBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const DocumentEditFormState()) {
    // Перечисляем ивенты
    on<DocumentEditFormIsDocExist>(_onDocumentEditFormIsDocExist);

    on<DocumentEditFormAddDoc>(_onDocumentEditFormAddDoc);
    on<DocumentEditFormAddDocVersion>(_onDocumentEditFormAddDocVersion);

    on<DocumentEditFormGetDoc>(_onDocumentEditFormGetDoc);
    on<DocumentEditFormGetLatestDocVersion>(
        _onDocumentEditFormGetLatestDocVersion);

    on<DocumentEditFormDocNameChanged>(_onDocumentEditFormdocNameChanged);
    on<DocumentEditFormDocVersionPathChanged>(
        _onDocumentEditFormDocVersionPathChanged);
    on<DocumentEditFormDocCreateDateChanged>(
        _onDocumentEditFormDocCreateDateChanged);
    on<DocumentEditFormDocVersionVersionChanged>(
        _onDocumentEditFormdocVersionChanged);
    on<DocumentEditFormDocVersionCreateDateChanged>(
        onDocumentEditFormDocVersionCreateDateChanged);
    on<DocumentEditFormDocParentNameChanged>(
        _onDocumentEditFormDocParentNameChanged);
    on<DocumentEditFormDocVersionInfoChanged>(
        _onDocumentEditFormDocVersionInfoChanged);
    on<DocumentEditFormDocVersionParentChanged>(
        _onDocumentEditFormDocVersionParentChanged);
    on<DocumentEditFormDocVersionDocNameChanged>(
        _onDocumentEditFormDocVersionDocNameChanged);
    on<DocumentEditFormDocOwnerChanged>(_onDocumentEditFormDocOwnerChanged);
    on<DocumentEditFormInit>(_onDocumentEditFormInit);
    on<DocumentEditFormDocExpectedCompletionDateChanged>(
        _onDocumentEditFormDocExpectedCompletionDateChanged);
    on<DocumentEditFormDocVersionCreatorEmployeeChanged>(
        _onDocumentEditFormDocVersionCreatorEmployeeChanged);
    on<DocumentEditFormCompanyChanged>(_onDocumentEditFormCompanyChanged);
    onCreate();
  }

  final Repository _dataRepository;

 



  @override
  void onEvent(DocumentEditFormEvent event) {
    super.onEvent(event);
    debugPrint("DocumentEditFormBloc[$hashCode] event ${event.runtimeType}");
  }

  void onCreate() {
    debugPrint("DocumentEditFormBloc[$hashCode] created");
  }

  @override
  Future<void> close() {
    debugPrint("DocumentEditFormBloc[$hashCode] closed");
    return super.close();
  }


  FutureOr<void> _onDocumentEditFormIsDocExist(DocumentEditFormIsDocExist event,
      Emitter<DocumentEditFormState> emit) async {
    emit(state.copyWith(
      status: () => DocumentEditFormStatus.sending,
    ));
    if (await _dataRepository.checkDocumentExist(event.docName)) {
      emit(state.copyWith(
        status: () => DocumentEditFormStatus.documentVersionAdd,
      ));
    } else {
      emit(state.copyWith(
        status: () => DocumentEditFormStatus.documentAdd,
      ));
    }
  }

  FutureOr<void> _onDocumentEditFormAddDoc(
      DocumentEditFormAddDoc event, Emitter<DocumentEditFormState> emit) async {
    if (state.status == DocumentEditFormStatus.documentAdd) {
      emit(state.copyWith(
        status: () => DocumentEditFormStatus.sending,
      ));
      final regex = RegExp(r'^\[\s*(.+?)\]\s');
      final match = regex.firstMatch(state.document.name ?? "");
      if (match != null && match.groupCount > 0) {
        if (!await _dataRepository
            .checkDocumentFilterExist(match.group(1) ?? "")) {
          _dataRepository.addDocumentFilter(match.group(1) ?? "");
        }
      }
      await _dataRepository
          .addDocument(state.document)
          .whenComplete(() => {
                emit(state.copyWith(
                  status: () => DocumentEditFormStatus.documentVersionAdd,
                )),
              })
          .onError((error, stackTrace) => emit(state.copyWith(
                status: () => DocumentEditFormStatus.failure,
              )));
      if (await _dataRepository.checkDocumentExist(state.document.name ?? '')) {
        await documentEditFormAddEventToEventTable(
            emit,
            Event(
                eventId: 0,
                createDate: state.document.createDate,
                eventType: "Документ добавлен",
                info: "[Добавлен новый документ] ${state.document.name}",
                attachedDocumentName: state.document.name,
                attachedDocumentVersion: "",
                nextEvent: '',
                prevEvent: '',
                companyName: state.document.companyName,
                creatorEmployeeName: state.document.documentOwner));
      }
      _dataRepository.addEventToBus(const RepositoryEvent(
          eventType: RepositoryEventType.updateDocsEvent));
            _dataRepository.addEventToBus(RepositoryEvent(
          eventType: RepositoryEventType.addEventFromDocCreated,docPayload: state.document));
    }
  }

  FutureOr<void> documentEditFormAddEventToEventTable(
      Emitter<DocumentEditFormState> emit, Event eventToCreate) async {
    await _dataRepository.addEvent(eventToCreate);
  }

  FutureOr<void> _onDocumentEditFormAddDocVersion(
      DocumentEditFormAddDocVersion event,
      Emitter<DocumentEditFormState> emit) async {
    await _dataRepository.addDocumentVersion(state.docVersion);
    await documentEditFormAddEventToEventTable(
        emit,
        Event(
            eventId: 0,
            createDate: state.document.createDate,
            eventType: "Добавлена версия документа",
            info:
                "[Добавлена версия документа] ${state.docVersion.name} ${state.docVersion.version}",
            attachedDocumentName: state.document.name,
            attachedDocumentVersion: state.docVersion.version,
            nextEvent: '',
            prevEvent: '',
            companyName: state.document.companyName,
            creatorEmployeeName: state.document.documentOwner));
    _dataRepository.addEventToBus(
        const RepositoryEvent(eventType: RepositoryEventType.updateDocsEvent));
    _dataRepository.addEventToBus(const RepositoryEvent(
        eventType: RepositoryEventType.updateEventsEvent));
    _dataRepository.addEventToBus(const RepositoryEvent(
        eventType: RepositoryEventType.updateDocVersionEvent));
  }

  FutureOr<void> _onDocumentEditFormGetDoc(
      DocumentEditFormGetDoc event, Emitter<DocumentEditFormState> emit) {}

  FutureOr<void> _onDocumentEditFormGetLatestDocVersion(
      DocumentEditFormGetLatestDocVersion event,
      Emitter<DocumentEditFormState> emit) {}

  FutureOr<void> _onDocumentEditFormdocNameChanged(
      DocumentEditFormDocNameChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      document: () => state.document.copyWith(name: event.docName),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocVersionPathChanged(
      DocumentEditFormDocVersionPathChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      docVersion: () => state.docVersion.copyWith(path: event.docVersionPath),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocCreateDateChanged(
      DocumentEditFormDocCreateDateChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      document: () => state.document.copyWith(createDate: event.docCreateDate),
    ));
  }

  FutureOr<void> _onDocumentEditFormdocVersionChanged(
      DocumentEditFormDocVersionVersionChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      docVersion: () => state.docVersion.copyWith(version: event.docVersion),
    ));
  }

  FutureOr<void> _onDocumentEditFormInit(
      DocumentEditFormInit event, Emitter<DocumentEditFormState> emit) async {
    emit(state.copyWith(
      status: () => DocumentEditFormStatus.sending,
    ));
    //Последняя версия документа (если существует)
    String docversionInitValue = "0.0.1";
    if (await _dataRepository.checkDocumentAnyVersionExist(event.docName)) {
      DocumentVersion latestVersionWithoutFormatCheck =
          await _dataRepository.getDocumentLatestVersion(event.docName);
      final regex = RegExp(r'^\d+\.\d+\.\d+$');
      if (regex.hasMatch(latestVersionWithoutFormatCheck.version ?? "")) {
        docversionInitValue =
            incrementVersion(latestVersionWithoutFormatCheck.version ?? "");
      }
    }
    //Список компаний
    List<Company> companies = await _dataRepository.getCompanies();
    List<String> companyNameOptionsNewValue = [];
    for (var company in companies) {
      companyNameOptionsNewValue.add(company.companyName ?? '');
    }
    emit(const DocumentEditFormState());
    emit(state.copyWith(
      document: () => state.document.copyWith(
        companyName: companyNameOptionsNewValue.first,
        name: event.docName,
        createDate: event.docCreateDate,
        documentOwner: event.docOwner,
        expectedCompletionDate: event.docExpectedCompletionDate,
      ),
      docVersion: () => state.docVersion.copyWith(
          name: event.docName,
          createDate: event.docVersionCreateDate,
          creatorEmployee: event.docOwner,
          path: event.docVersionPath,
          version: docversionInitValue),
      companyNameOptions: () => companyNameOptionsNewValue,
    ));

    if (await _dataRepository.checkDocumentExist(event.docName)) {
      emit(state.copyWith(
        status: () => DocumentEditFormStatus.documentVersionAdd,
      ));
    } else {
      emit(state.copyWith(
        status: () => DocumentEditFormStatus.documentAdd,
      ));
    }
   
  }

  FutureOr<void> _onDocumentEditFormDocParentNameChanged(
      DocumentEditFormDocParentNameChanged event,
      Emitter<DocumentEditFormState> emit) async {
    List<Document> filteredByNameDocuments = await _dataRepository.getDocuments(
        byNameContainsString: event.docParentName);
    List<String> docParentNameOptionsNewValue = [];
    for (var doc in filteredByNameDocuments) {
      docParentNameOptionsNewValue.add(doc.name ?? '');
    }
    emit(state.copyWith(
        document: () =>
            state.document.copyWith(parentDocumentName: event.docParentName),
        docParentNameOptions: () => docParentNameOptionsNewValue));
  }

  FutureOr<void> _onDocumentEditFormDocOwnerChanged(
      DocumentEditFormDocOwnerChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      document: () => state.document.copyWith(documentOwner: event.docOwner),
    ));
  }

  FutureOr<void> onDocumentEditFormDocVersionCreateDateChanged(
      DocumentEditFormDocVersionCreateDateChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      docVersion: () => state.docVersion.copyWith(createDate: event.createDate),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocVersionInfoChanged(
      DocumentEditFormDocVersionInfoChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      docVersion: () => state.docVersion.copyWith(info: event.docVersionInfo),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocVersionParentChanged(
      DocumentEditFormDocVersionParentChanged event,
      Emitter<DocumentEditFormState> emit) async {
    List<DocumentVersion> filteredByDocVersion =
        await _dataRepository.getDocumentVersions(state.document.name ?? '',
            byNameContainsString: event.parentDocVersion);

    List<String> docVersionParentOptionsNewValue = [];
    for (var docVersion in filteredByDocVersion) {
      docVersionParentOptionsNewValue.add(docVersion.version ?? '');
    }
    emit(state.copyWith(
        docVersion: () =>
            state.docVersion.copyWith(parentVersion: event.parentDocVersion),
        docVersionParentOptions: () => docVersionParentOptionsNewValue));
  }

  FutureOr<void> _onDocumentEditFormDocVersionDocNameChanged(
      DocumentEditFormDocVersionDocNameChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      docVersion: () =>
          state.docVersion.copyWith(name: event.docVersionDocName),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocExpectedCompletionDateChanged(
      DocumentEditFormDocExpectedCompletionDateChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      document: () => state.document
          .copyWith(expectedCompletionDate: event.docExpectedCompetionDate),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocVersionCreatorEmployeeChanged(
      DocumentEditFormDocVersionCreatorEmployeeChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      docVersion: () =>
          state.docVersion.copyWith(creatorEmployee: event.creatorEmployee),
    ));
  }

  FutureOr<void> _onDocumentEditFormCompanyChanged(
      DocumentEditFormCompanyChanged event,
      Emitter<DocumentEditFormState> emit) {
    emit(state.copyWith(
      document: () => state.document.copyWith(companyName: event.company),
    ));
  }
}

String incrementVersion(String version) {
  List<String> parts = version.split('.');

  int x = int.parse(parts[0]);
  int y = int.parse(parts[1]);
  int z = int.parse(parts[2]);

  z++;

  if (z > 9) {
    z = 0;
    y++;
  }

  if (y > 9) {
    y = 0;
    x++;
    if (x > 9) {
      x = 9;
    }
  }

  return '$x.$y.$z';
}


