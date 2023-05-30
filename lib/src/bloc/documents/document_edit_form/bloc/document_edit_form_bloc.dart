import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import '/src/resources/repository.dart';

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
    on<DocumentEditFormDocExpectedCompletionDateChanged>(_onDocumentEditFormDocExpectedCompletionDateChanged);
    on<DocumentEditFormDocVersionCreatorEmployeeChanged>(_onDocumentEditFormDocVersionCreatorEmployeeChanged);
  }

  final Repository _dataRepository;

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
      await _dataRepository
          .addDocument(state.document)
          .whenComplete(() => emit(state.copyWith(
                status: () => DocumentEditFormStatus.documentVersionAdd,
              )))
          .onError((error, stackTrace) => emit(state.copyWith(
                status: () => DocumentEditFormStatus.failure,
              )));
          _dataRepository.addEventToBus(RepositoryEvent.updateDocsEvent);
      
    }
  }

  FutureOr<void> _onDocumentEditFormAddDocVersion(
      DocumentEditFormAddDocVersion event,
      Emitter<DocumentEditFormState> emit) async {
        
    await _dataRepository.addDocumentVersion(state.docVersion);
    _dataRepository.addEventToBus(RepositoryEvent.updateDocsEvent);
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
      DocumentEditFormInit event, Emitter<DocumentEditFormState> emit) {
    emit(const DocumentEditFormState());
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

    List<DocumentVersion> filteredByDocVersion = await _dataRepository
        .getDocumentVersions(state.document.name ?? '',byNameContainsString : event.parentDocVersion);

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

  FutureOr<void> _onDocumentEditFormDocExpectedCompletionDateChanged(DocumentEditFormDocExpectedCompletionDateChanged event, Emitter<DocumentEditFormState> emit) {
        emit(state.copyWith(
      document: () => state.document.copyWith(expectedCompletionDate: event.docExpectedCompetionDate),
    ));
  }

  FutureOr<void> _onDocumentEditFormDocVersionCreatorEmployeeChanged(DocumentEditFormDocVersionCreatorEmployeeChanged event, Emitter<DocumentEditFormState> emit) {
         emit(state.copyWith(
      docVersion: () => state.docVersion.copyWith(creatorEmployee: event.creatorEmployee),
    ));
  }
}
