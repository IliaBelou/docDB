import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:equatable/equatable.dart';
import '/src/resources/repository.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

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
    on<DocumentVersionDialogFileShow>(_onDocumentVersionDialogFileShow);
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

  FutureOr<void> _onDocumentVersionDialogFileShow(
      DocumentVersionDialogFileShow event,
      Emitter<DocumentVersionDialogState> emit) async {
    String separator, separatorWithQuoting;

    if (Platform.isWindows) {
      separator = r'\';
      separatorWithQuoting = '\\';
    } else {
      separator = r'/';
      separatorWithQuoting = '/';
    }
    String fileNameWithExtension =
        (event.documentVersion.path ?? '').split(separator).last;
    String exTension = fileNameWithExtension.split('.').last;
    Directory current = Directory.current;
    await File(event.documentVersion.path ?? '').copy('temp.$exTension');
    Uri uriToFile = Uri.file("${current.path}/temp.$exTension",
        windows: Platform.isWindows);
    launchUrl(uriToFile);
  }
}
