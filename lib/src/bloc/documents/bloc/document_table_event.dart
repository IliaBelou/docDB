part of 'document_table_bloc.dart';


abstract class DocumentTableEvent extends Equatable {
  const DocumentTableEvent();

  @override
  List<Object> get props => [];
}

class DocumentTableGetAllDocsRequested extends DocumentTableEvent {
  const DocumentTableGetAllDocsRequested();
}

class DocumentTableDeleted extends DocumentTableEvent {
  const DocumentTableDeleted(this.document);

  final Document document;

  @override
  List<Object> get props => [document];
}

// class DocumentTableFilterChanged extends DocumentTableEvent {
//   const DocumentTableFilterChanged(this.filter);

//   final DocumentTableFilter filter;

//   @override
//   List<Object> get props => [filter];
// }

