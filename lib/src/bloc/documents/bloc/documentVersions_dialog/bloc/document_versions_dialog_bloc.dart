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
    on<DocumentVersionDialogCopyVersionToLocalRepository>(
        _onDocumentVersionDialogCopyVersionToLocalRepository);
    on<DocumentVersionDialogShowDocumentInRepository>(
        _onDocumentVersionDialogShowDocumentInRepository);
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

  FutureOr<void> _onDocumentVersionDialogCopyVersionToLocalRepository(
      DocumentVersionDialogCopyVersionToLocalRepository event,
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

    await File(event.documentVersion.path ?? '')
        .copy('localRepository$separator${event.documentVersion.name}');
  }

  FutureOr<void> _onDocumentVersionDialogShowDocumentInRepository(
      DocumentVersionDialogShowDocumentInRepository event,
      Emitter<DocumentVersionDialogState> emit) async {
    Directory current = Directory.current;

    String separator, separatorWithQuoting;
     if (Platform.isWindows) {
      separator = r'\';
      separatorWithQuoting = '\\';
    } else {
      separator = r'/';
      separatorWithQuoting = '/';
    }
    String repoName = "localRepository";
    String path = '${current.path}$separator$repoName$separator${event.docName}'; 
     if (event.docName.isEmpty) {
      path = path.replaceAll("/", "\\"); // necessary for Windows
      await Process.start('explorer', [path]);
    } 
    else {
      //TODO: написать кроссплатформенный вариант
      ProcessResult result = await 
        Process.run('cmd', ['/c', 'start', '', path]);
      if (result.exitCode == 0) {
        // good
      } 
      else {
        // bad
      }
   }
  }
}
