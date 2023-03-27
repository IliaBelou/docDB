part of 'document_add_form_bloc.dart';


enum DocumentAddFormStatus { initial, documentAdd, documentVersionAdd, sending,success, failure }

// abstract class DocumentAddFormState extends Equatable {
//   const DocumentAddFormState();
  
//   @override
//   List<Object> get props => [];
// }

// class DocumentAddFormInitial extends DocumentAddFormState {}
class DocumentAddFormState extends Equatable {
  const DocumentAddFormState({
    this.status = DocumentAddFormStatus.initial,
    this.document = const Document(documentId: 0,name: '',createDate: '',documentOwner: '',docvers: '',parentDocumentId: 0),
    this.docVersion = const DocumentVersion(0, "_createDate", "name", "_version", 0, "_approvedEmployeeId", "_path", 0, "_info")
  });

  // Какие параметры хранит состояние
  final DocumentAddFormStatus status;
  final Document document;
  final DocumentVersion docVersion;

  DocumentAddFormState copyWith({
    DocumentAddFormStatus Function()? status,
    Document Function()? document,
    DocumentVersion Function()? docVersion,
  }) {
    return DocumentAddFormState(
      status: status != null ? status() : this.status,
      document: document != null ? document() : this.document,
      docVersion: docVersion != null ? docVersion() : this.docVersion
    );
  }

  @override
  List<Object?> get props => [
        status,
        document,
        docVersion
      ];
}