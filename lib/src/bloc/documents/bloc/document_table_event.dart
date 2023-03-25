part of 'document_table_bloc.dart';


abstract class DocumentTableEvent extends Equatable {
  const DocumentTableEvent();

  @override
  List<Object> get props => [];
}

class DocumentTableGetAllDocsRequested extends DocumentTableEvent {
  const DocumentTableGetAllDocsRequested();
}

class DocumentTableDocSelected extends DocumentTableEvent {
  const DocumentTableDocSelected(this.doc);

  final Document doc;
}

class DocumentTableDocUnSelected extends DocumentTableEvent {
  const DocumentTableDocUnSelected(this.doc);

  final Document doc;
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

