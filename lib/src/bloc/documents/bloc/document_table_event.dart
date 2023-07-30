part of 'document_table_bloc.dart';

// В Flutter Bloc события (events) определяются как классы, потому что события это не просто данные, а действия, 
//которые происходят в приложении и изменяют его состояние. Классы событий могут содержать информацию о том, какие действия должны быть 
//выполнены и какие данные необходимы для их выполнения.

// Классы событий могут содержать различные свойства и методы, которые могут использоваться для передачи данных и обработки действий. 
//Например, класс события может содержать данные, которые должны быть отправлены в блок, а также методы для их обработки.

// Классы событий также могут быть расширены и использоваться для реализации более сложной логики, такой как 
//комбинация нескольких действий или определение условий, при которых действие должно быть выполнено.

abstract class DocumentTableEvent extends Equatable {
  const DocumentTableEvent();

  @override
  List<Object> get props => [];
}

class DocumentTableGetUpdateAllDocsSubscription extends DocumentTableEvent {
  const DocumentTableGetUpdateAllDocsSubscription();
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

}

class DocumentTableGetDocumentVersions extends DocumentTableEvent {
  const DocumentTableGetDocumentVersions(this.docName);

  final String docName;
}

class DocumentTableFieldChanged extends DocumentTableEvent {
  const DocumentTableFieldChanged(this.documentName,this.fieldName,this.newFieldValue);

  final String documentName;
  final String fieldName;
  final String newFieldValue;
}

class DocumentTableSort extends DocumentTableEvent {
  const DocumentTableSort(this.columnIndex,this.ascending);

  final int columnIndex;
  final bool ascending;
}

class DocumentTableChangeParentIndex extends DocumentTableEvent {
  const DocumentTableChangeParentIndex(this.indexPressed);

  final int indexPressed;
}

class DocumentTableChangedocToFindStr extends DocumentTableEvent {
  const DocumentTableChangedocToFindStr(this.docToFindStr);

  final String docToFindStr;
}

class DocumentTableFilter extends DocumentTableEvent {
  const DocumentTableFilter();
}

class DocumentTableChangeSelectedTags extends DocumentTableEvent {
  const DocumentTableChangeSelectedTags(this.tagsSelected);

  final List<String> tagsSelected;
}

class DocumentTableDocNamesToShort extends DocumentTableEvent {
  const DocumentTableDocNamesToShort(this.docNameToShort);

  final bool docNameToShort;
}
