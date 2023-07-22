part of 'document_versions_dialog_bloc.dart';

abstract class DocumentVersionDialogEvent extends Equatable {
  const DocumentVersionDialogEvent();

  @override
  List<Object> get props => [];
}

class DocumentVersionDialogGetDocumentVersions
    extends DocumentVersionDialogEvent {
  const DocumentVersionDialogGetDocumentVersions(this.docName);

  final String docName;
}

class DocumentVersionDialogUpdateAllVersionSubscription
    extends DocumentVersionDialogEvent {
  const DocumentVersionDialogUpdateAllVersionSubscription();
}

class DocumentVersionDialogFileShow extends DocumentVersionDialogEvent {
  const DocumentVersionDialogFileShow(this.documentVersion);

  final DocumentVersion documentVersion;
}

class DocumentVersionDialogCopyVersionToLocalRepository
    extends DocumentVersionDialogEvent {
  const DocumentVersionDialogCopyVersionToLocalRepository(this.documentVersion);

  final DocumentVersion documentVersion;
}

class DocumentVersionDialogShowDocumentInRepository
    extends DocumentVersionDialogEvent {
  const DocumentVersionDialogShowDocumentInRepository(this.docName);

  final String docName;
}

class DocumentVersionDialogSendEmail extends DocumentVersionDialogEvent {
  const DocumentVersionDialogSendEmail(this.mailTo);

  final String mailTo;
}

class DocumentVersionDialogVersionStateInRepo
    extends DocumentVersionDialogEvent {
  const DocumentVersionDialogVersionStateInRepo(
      this.versionState, this.lastModified);

  final bool versionState;
  final String lastModified;
}
