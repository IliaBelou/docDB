part of 'document_edit_form_bloc.dart';


enum DocumentEditFormStatus { initial, documentAdd, documentVersionAdd, sending,success, failure }

// abstract class DocumentEditFormState extends Equatable {
//   const DocumentEditFormState();
  
//   @override
//   List<Object> get props => [];
// }

// class DocumentEditFormInitial extends DocumentEditFormState {}
class DocumentEditFormState extends Equatable {
  const DocumentEditFormState({
    this.status = DocumentEditFormStatus.initial,
    this.document = const Document(documentId: 0,name: '',createDate: '',documentOwner: '',docvers: '',parentDocumentName: ''),
    this.docVersion = const DocumentVersion(0, "_createDate", "name", "_version", 0, "_approvedEmployeeId", "_path", '', "_info"),
    this.docParentNameOptions = const []
  });

  // Какие параметры хранит состояние
  final DocumentEditFormStatus status;
  final Document document;
  final DocumentVersion docVersion;
  final List<String> docParentNameOptions;
 

  DocumentEditFormState copyWith({
    DocumentEditFormStatus Function()? status,
    Document Function()? document,
    DocumentVersion Function()? docVersion,
    List<String> Function()? docParentNameOptions,
  }) {
    return DocumentEditFormState(
      status: status != null ? status() : this.status,
      document: document != null ? document() : this.document,
      docVersion: docVersion != null ? docVersion() : this.docVersion,
      docParentNameOptions: docParentNameOptions != null ? docParentNameOptions() : this.docParentNameOptions
    );
  }

  @override
  List<Object?> get props => [
        status,
        document,
        docVersion
      ];
}