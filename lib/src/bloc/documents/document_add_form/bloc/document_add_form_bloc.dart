import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import '/src/resources/repository.dart';

part 'document_add_form_event.dart';
part 'document_add_form_state.dart';

class DocumentAddFormBloc extends Bloc<DocumentAddFormEvent, DocumentAddFormState> {
  DocumentAddFormBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const DocumentAddFormState()) {
          // Перечисляем ивенты
    on<DocumentAddFormIsDocExistRequested>(_onDocumentAddFormIsDocExistRequested);
    on<DocumentAddFormAddDocRequested>(_onDocumentAddFormAddDocRequested);
    on<DocumentAddFormAddDocVersionRequested>(_onDocumentAddFormAddDocVersionRequested);
    on<DocumentAddFormGetDocRequested>(_onDocumentAddFormGetDocRequested);
    on<DocumentAddFormGetLatestDocVersionRequested>(_onDocumentAddFormGetLatestDocVersionRequested);
    on<DocumentAddFormDocNameChanged>(_onDocumentAddFormdocNameChanged);
    on<DocumentAddFormPathChanged>(_onDocumentAddFormpathChanged);
    on<DocumentAddFormDocCreateDateChanged>(_onDocumentAddFormcreateDateChanged);
    on<DocumentAddFormDocVersionChanged>(_onDocumentAddFormdocVersionChanged);
    on<DocumentAddFormInit>(_onDocumentAddFormInit);
  }

  final Repository _dataRepository;


  FutureOr<void> _onDocumentAddFormIsDocExistRequested(DocumentAddFormIsDocExistRequested event, Emitter<DocumentAddFormState> emit) async {
    if (await _dataRepository.checkDocumentExist(event.docName) ) {
        emit(state.copyWith(
          status:() => DocumentAddFormStatus.documentVersionAdd,
        ));
    }else {
         emit(state.copyWith(
          status:() => DocumentAddFormStatus.documentAdd,
        ));
    }
  }

  FutureOr<void> _onDocumentAddFormAddDocRequested(DocumentAddFormAddDocRequested event, Emitter<DocumentAddFormState> emit) {
  }


  FutureOr<void> _onDocumentAddFormAddDocVersionRequested(DocumentAddFormAddDocVersionRequested event, Emitter<DocumentAddFormState> emit) {

  }

  FutureOr<void> _onDocumentAddFormGetDocRequested(DocumentAddFormGetDocRequested event, Emitter<DocumentAddFormState> emit) {

  }

  FutureOr<void> _onDocumentAddFormGetLatestDocVersionRequested(DocumentAddFormGetLatestDocVersionRequested event, Emitter<DocumentAddFormState> emit) {

  }

  FutureOr<void> _onDocumentAddFormdocNameChanged(DocumentAddFormDocNameChanged event, Emitter<DocumentAddFormState> emit) {
    emit(
      state.copyWith(
       document : () => state.document.copyWith(name: event.docName),
      )
    );
  }

  FutureOr<void> _onDocumentAddFormpathChanged(DocumentAddFormPathChanged event, Emitter<DocumentAddFormState> emit) {
        emit(
      state.copyWith(
       docVersion : () => state.docVersion.copyWith(path: event.path),
      )
    );
  }

  FutureOr<void> _onDocumentAddFormcreateDateChanged(DocumentAddFormDocCreateDateChanged event, Emitter<DocumentAddFormState> emit) {
    
  }

  FutureOr<void> _onDocumentAddFormdocVersionChanged(DocumentAddFormDocVersionChanged event, Emitter<DocumentAddFormState> emit) {
  }

  FutureOr<void> _onDocumentAddFormInit(DocumentAddFormInit event, Emitter<DocumentAddFormState> emit) {
     emit(const DocumentAddFormState());
  }
}
