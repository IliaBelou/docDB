import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/document.dart';
import 'package:meta/meta.dart';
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

  FutureOr<void> _onDocumentDeleted(DocumentTableDeleted event, Emitter<DocumentTableState> emit) {

  }
}

