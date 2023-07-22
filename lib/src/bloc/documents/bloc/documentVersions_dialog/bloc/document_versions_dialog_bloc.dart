import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:equatable/equatable.dart';
import '/src/resources/repository.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import '/src/global.dart';
import 'package:intl/intl.dart';
import 'package:flutter/src/foundation/print.dart';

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
    on<DocumentVersionDialogSendEmail>(_onDocumentVersionDialogSendEmail);
    on<DocumentVersionDialogVersionStateInRepo>(
        _onDocumentVersionDialogVersionStateInRepo);
    on<DocumentVersionDialogUpdateAllVersionSubscription>(
        _onDocumentVersionDialogUpdateAllVersionSubscription);
    onCreate();
  }

  final Repository _dataRepository;
  final Ticker _ticker = const Ticker();
  StreamSubscription<int>? _tickerSubscription;

  @override
  void onEvent(DocumentVersionDialogEvent event) {
    super.onEvent(event);
    debugPrint(
        "DocumentVersionDialogBloc[$hashCode] event ${event.runtimeType}");
  }

  void onCreate() {
    debugPrint("DocumentVersionDialogBloc[$hashCode] created");
  }

  @override
  Future<void> close() {
    debugPrint("DocumentVersionDialogBloc[$hashCode] closed");
    _tickerSubscription?.cancel();
    return super.close();
  }

  FutureOr<void> _onDocumentVersionDialogUpdateAllVersionSubscription(
      DocumentVersionDialogUpdateAllVersionSubscription event,
      Emitter<DocumentVersionDialogState> emit) async {
    await emit.forEach<RepositoryEvent>(
      _dataRepository.eventStream,
      onData: (eventName) {
        if (eventName.eventType == RepositoryEventType.updateDocVersionEvent) {
          add(DocumentVersionDialogGetDocumentVersions(
              state.documentsVersions.first.name ?? ""));
          return state;
        } else {
          return state;
        }
      },
      onError: (_, __) =>
          state.copyWith(status: () => DocumentVersionDialogStatus.failure),
    );
  }

  FutureOr<void> _onDocumentVersionDialogGetDocumentVersions(
      DocumentVersionDialogGetDocumentVersions event,
      Emitter<DocumentVersionDialogState> emit) async {
    emit(state.copyWith(status: () => DocumentVersionDialogStatus.loading));
    List<DocumentVersion> documentVesions =
        await _dataRepository.getDocumentVersions(event.docName);
    emit(state.copyWith(
        documentsVersionOfSelectedDoc: () => documentVesions,
        status: () => DocumentVersionDialogStatus.success));
    //periodic event
    _tickerSubscription?.cancel();
    _tickerSubscription = _ticker
        .tick(ticks: 30)
        .listen((duration) => (checkFileVersionInRepo()));
  }

  void checkFileVersionInRepo() async {
    Directory current = Directory.current;
    String repoName = "localRepository";
    String path;
    if (state.documentsVersions.isNotEmpty) {
      path =
          '${current.path}${Platform.pathSeparator}$repoName${Platform.pathSeparator}${state.documentsVersions.first.name}';

      if (await File(path).exists()) {
        DateTime lastmodified = await File(path).lastModified();
        bool newVersionInRepo = true;
        for (var docVers in state.documentsVersions) {
          if (docVers.createDate ==
              DateFormat(config.dateAndTimeFormat).format(lastmodified)) {
            newVersionInRepo = false;
          }
        }
        add(DocumentVersionDialogVersionStateInRepo(newVersionInRepo,
            DateFormat(config.dateAndTimeFormat).format(lastmodified)));
        if (newVersionInRepo) {
          debugPrint("${state.documentsVersions.first.name} new version");
        }
      }
    }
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
    String path =
        '${current.path}$separator$repoName$separator${event.docName}';
    if (event.docName.isEmpty) {
      path = path.replaceAll("/", "\\"); // necessary for Windows
      await Process.start('explorer', [path]);
    } else {
      //TODO: написать кроссплатформенный вариант
      ProcessResult result =
          await Process.run('cmd', ['/c', 'start', '', path]);
      if (result.exitCode == 0) {
        // good
      } else {
        // bad
      }
    }
  }

  FutureOr<void> _onDocumentVersionDialogSendEmail(
      DocumentVersionDialogSendEmail event,
      Emitter<DocumentVersionDialogState> emit) {
    Uri emailLaunchUri = Uri(
        scheme: 'mailto',
        path: 'smith@example.com',
        query: encodeQueryParameters(<String, String>{
          'subject': 'Example Subject & Symbols are allowed!',
          'body': r'file///c:\smerfit - 21032023.txt'
        }));
    launchUrl(emailLaunchUri);
  }

  FutureOr<void> _onDocumentVersionDialogVersionStateInRepo(
      DocumentVersionDialogVersionStateInRepo event,
      Emitter<DocumentVersionDialogState> emit) {
    emit(state.copyWith(
        newVersionInRepo: () => event.versionState,
        newVersionLastModified: () => event.lastModified));
  }
}

String? encodeQueryParameters(Map<String, String> params) {
  return params.entries
      .map((MapEntry<String, String> e) =>
          '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
      .join('&');
}

class Ticker {
  const Ticker();
  Stream<int> tick({required int ticks}) {
    return Stream.periodic(const Duration(seconds: 1), (x) => ticks);
  }
}
