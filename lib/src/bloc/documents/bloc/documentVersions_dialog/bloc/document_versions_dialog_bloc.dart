import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:equatable/equatable.dart';
import '/src/resources/repository.dart';

part 'document_versions_dialog_event.dart';
part 'document_versions_dialog_state.dart';

class DocumentVersionDialogBloc
    extends Bloc<DocumentVersionDialogEvent, DocumentVersionDialogState> {
  DocumentVersionDialogBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const DocumentVersionDialogState()) {
    // Перечисляем ивенты
    on<DocumentVersionDialogGetDocumentVersions>(
        _onDocumentVersionDialogGetDocumentVersions);
  }

  final Repository _dataRepository;

  FutureOr<void> _onDocumentVersionDialogGetDocumentVersions(
      DocumentVersionDialogGetDocumentVersions event,
      Emitter<DocumentVersionDialogState> emit) async {
    emit(state.copyWith(status: () => DocumentVersionDialogStatus.loading));
    List<DocumentVersion> documentVesions =
        await _dataRepository.getDocumentVersions(event.docName);
    emit(state.copyWith(
        documentsVersionOfSelectedDoc: () => documentVesions,
        status: () => DocumentVersionDialogStatus.success));
  }
}
