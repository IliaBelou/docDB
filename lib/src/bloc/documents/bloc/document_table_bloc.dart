import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:equatable/equatable.dart';
import '/src/resources/repository.dart';

part 'document_table_event.dart';
part 'document_table_state.dart';


class DocumentTableBloc extends Bloc<DocumentTableEvent, DocumentTableState> {
  DocumentTableBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const DocumentTableState()) {
          // Перечисляем ивенты
    on<DocumentTableGetAllDocsRequested>(_onGetAllDocsRequested);
    on<DocumentTableDeleted>(_onDocumentDeleted);
    on<DocumentTableDocSelected>(_onDocumentTableDocSelected);
    on<DocumentTableDocUnSelected>(_onDocumentTableDocUnSelected);
    on<DocumentTableGetDocumentVersions>(_onDocumentTableGetDocumentVersions);
  }

  final Repository _dataRepository;

  //Вызываем методы _dataRepository, и новые состояния Bloc через emit
  FutureOr<void> _onGetAllDocsRequested(DocumentTableGetAllDocsRequested event, Emitter<DocumentTableState> emit) async {
    //TODO: обработать состояние failure
    emit(state.copyWith(status: () => DocumentTableStatus.loading));
        List<Document> documentsModel = await _dataRepository.getAllDocuments();
        emit(state.copyWith(
          status:() => DocumentTableStatus.success,
          documents: () => documentsModel,
        ));
  }

  FutureOr<void> _onDocumentDeleted(DocumentTableDeleted event, Emitter<DocumentTableState> emit) async {
    emit(state.copyWith(status: () => DocumentTableStatus.loading));
    await _dataRepository.deleteDocumentVersions(event.document.name ?? ' ');
    await _dataRepository.deleteDocument(event.document.name ?? ' ');
    await _dataRepository.deleteDocumentFolder(event.document.name ?? ' ');
    List<Document> documentsModel = await _dataRepository.getAllDocuments();
        emit(state.copyWith(
          status:() => DocumentTableStatus.success,
          documents: () => documentsModel,
        ));
  }

  FutureOr<void> _onDocumentTableDocSelected(DocumentTableDocSelected event, Emitter<DocumentTableState> emit) {
    if (!state.documentsSelected.contains(event.doc)) {
      List<Document> docs = List.from(state.documentsSelected);
      docs.add(event.doc);
      emit(state.copyWith(documentsSelected: () => docs));
    }
  }

  FutureOr<void> _onDocumentTableDocUnSelected(DocumentTableDocUnSelected event, Emitter<DocumentTableState> emit) {
      if (state.documentsSelected.contains(event.doc)) {
        List<Document> docs = List.from(state.documentsSelected);
        docs.remove(event.doc);
      emit(state.copyWith(documentsSelected: () => docs));
    }
  }

  FutureOr<void> _onDocumentTableGetDocumentVersions(DocumentTableGetDocumentVersions event, Emitter<DocumentTableState> emit) async {
    List<DocumentVersion> documentVesions = await _dataRepository.getDocumentVersions(event.docName);
    emit(state.copyWith(documentsVersionOfSelectedDoc:  () => documentVesions));
  }
}

