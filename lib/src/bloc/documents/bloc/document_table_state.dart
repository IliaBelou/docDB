part of 'document_table_bloc.dart';


enum DocumentTableStatus { initial, loading, success, failure }

class DocumentTableState extends Equatable {
  const DocumentTableState({
    this.status = DocumentTableStatus.initial,
    this.documents = const [],
    // this.filter = DocumentTableFilter.all,
    this.lastDeletedDocument,
  });

  // Какие параметры хранит состояние
  final DocumentTableStatus status;
  final List<Document> documents;
  // final DocumentTableFilter filter;
  final Document? lastDeletedDocument;

  // Iterable<Document> get filteredTodos => filter.applyAll(Document);

  DocumentTableState copyWith({
    DocumentTableStatus Function()? status,
    List<Document> Function()? documents,
    // DocumentTableFilter Function()? filter,
    Document? Function()? lastDeletedDocument,
  }) {
    return DocumentTableState(
      status: status != null ? status() : this.status,
      documents: documents != null ? documents() : this.documents,
      // filter: filter != null ? filter() : this.filter,
      lastDeletedDocument:
          lastDeletedDocument != null ? lastDeletedDocument() : this.lastDeletedDocument,
    );
  }

  
  @override
  List<Object?> get props => [
        status,
        documents,
        // filter,
        lastDeletedDocument,
      ];
}
