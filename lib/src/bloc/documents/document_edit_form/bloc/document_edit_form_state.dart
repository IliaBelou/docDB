part of 'document_edit_form_bloc.dart';

enum DocumentEditFormStatus {
  initial,
  documentAdd,
  documentVersionAdd,
  sending,
  success,
  failure
}

// abstract class DocumentEditFormState extends Equatable {
//   const DocumentEditFormState();

//   @override
//   List<Object> get props => [];
// }

// class DocumentEditFormInitial extends DocumentEditFormState {}
class DocumentEditFormState extends Equatable {
  const DocumentEditFormState({
    this.status = DocumentEditFormStatus.initial,
    this.document = const Document(
        documentId: 0,
        name: '',
        createDate: '',
        documentOwner: '',
        docvers: '',
        parentDocumentName: '',
        expectedCompletionDate: '',
        isCompleted: false,
        accessLevel: 0,
        lastChangedDate: '',
        companyName: ''),
    this.docVersion = const DocumentVersion(
        0,
        "_createDate",
        "name",
        "_version",
        0,
        "_approvedEmployeeId",
        "_path",
        '',
        "_info",
        "_employee"),
    this.docParentNameOptions = const [],
    this.docVersionParentOptions = const [],
    this.companyNameOptions = const [],
  });

  // Какие параметры хранит состояние
  final DocumentEditFormStatus status;
  final Document document;
  final DocumentVersion docVersion;
  final List<String> docParentNameOptions;
  final List<String> docVersionParentOptions;
  final List<String> companyNameOptions;

  DocumentEditFormState copyWith({
    DocumentEditFormStatus Function()? status,
    Document Function()? document,
    DocumentVersion Function()? docVersion,
    List<String> Function()? docParentNameOptions,
    List<String> Function()? docVersionParentOptions,
    List<String> Function()? companyNameOptions,
  }) {
    return DocumentEditFormState(
        status: status != null ? status() : this.status,
        document: document != null ? document() : this.document,
        docVersion: docVersion != null ? docVersion() : this.docVersion,
        docParentNameOptions: docParentNameOptions != null
            ? docParentNameOptions()
            : this.docParentNameOptions,
        docVersionParentOptions: docVersionParentOptions != null
            ? docVersionParentOptions()
            : this.docVersionParentOptions,
        companyNameOptions: companyNameOptions != null
            ? companyNameOptions()
            : this.companyNameOptions);
  }

  @override
  List<Object?> get props => [
        status,
        document,
        docVersion,
        docParentNameOptions,
        docVersionParentOptions,
        companyNameOptions
      ];
}
