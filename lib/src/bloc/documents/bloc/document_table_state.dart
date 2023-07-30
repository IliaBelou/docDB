part of 'document_table_bloc.dart';

// Класс состояния в архитектуре Flutter Bloc
enum DocumentTableStatus { initial, loading, success, failure }

class DocumentTableState extends Equatable {
  //Конструктор 
  const DocumentTableState({
    this.status = DocumentTableStatus.initial,
    this.documents = const [],
    this.filteredDocuments = const [],
    this.lastDeletedDocument, 
    this.documentsSelected = const [],
    this.documentsVersionOfSelectedDoc = const [],
    this.parentIndex = -1,
    this.docToFindStr = '',
    this.ascending = false,
    this.columnIndex = 0,
    this.tags = const [],
    this.tagsSelected = const [],
    this.docNameToShort = false,
  });

  // Какие параметры хранит состояние
  final DocumentTableStatus status;
  final List<Document> documents;
  final List<Document> filteredDocuments; 
  final Document? lastDeletedDocument;
  final List<Document> documentsSelected;
  final List<DocumentVersion> documentsVersionOfSelectedDoc;
  final List<String> tags;
  final List<String> tagsSelected;
  final int parentIndex; 
  final String docToFindStr;
  final bool ascending;
  final int columnIndex;
  final bool docNameToShort;
//////////////////////////////////////////////CopyWith//////////////////////////////////////////////////////////
// Q: Зачем нужен метод CopyWith?
// A: Метод позволяет создать копию объекта DocumentTableState с возможностью изменения только нужных полей, не трогая значения остальных полей.
//    Т.е. мы избавляем от необходимости вручную создавать новый класс, и копировать туда старые значения полей, которые мы не меняем.

// Q: Почему функция принимает в качестве аргументов функцию  - DocumentTableStatus Function()? status, что значит знак вопроса и скобки {} 
// A: Параметры заклюенные в {} являются необязательными, знак вопроса означает, что значение параметра может принимать NULL.
//  DocumentTableStatus Function()? status и List<Document> Function()? documents являются необязательными параметрами, которые могут быть переданы методу. 
//  Они принимают функции, которые возвращают новые значения для соответствующих полей объекта DocumentTableState.

// Q: Как выглядит вызов CopyWith  в таком виде?
// A: 
//  Испольвание copyWith в таком виде выглядит так:
//  emit(state.copyWith(
//           status:() => DocumentTableStatus.success,
//           documents: () => documentsModel,
//         ));
// где () => DocumentTableStatus.success ананонимная функция, которая возвращает documentTableStatus.success

// status() : this.status и documents() : this.documents - это условные операторы, которые проверяют, были ли переданы новые значения для 
// соответствующих полей. Если было передано новое значение, то используется оно, иначе используется текущее значение поля.

//Испольвание copyWith в таком виде выглядит так:
// emit(state.copyWith(
//           status:() => DocumentTableStatus.success,
//           documents: () => documentsModel,
//         ));
// где () => DocumentTableStatus.success ананонимная функция, которая возвращает ocumentTableStatus.success

//Такое построение CopyWith позволяет передавать null в поля в качестве аргумента(в этом случае новое значение копии сделанной CopyWith будет равна старой)
// Например, если вызвать метод copyWith() и передать новое значение для поля status, то будет создана копия объекта DocumentTableState, в которой 
// поле status будет иметь новое значение. Если для поля documents новое значение не будет передано, то в копии объекта DocumentTableState оно будет 
// равно текущему значению поля в исходном объекте.
// Использование метода copyWith в паттерне BLoC позволяет создавать измененные копии объектов состояний (state) 
// без необходимости создания новых экземпляров вручную каждый раз при изменении какого-либо поля состояния.

// Вместо этого, с помощью copyWith можно создать новый экземпляр состояния с измененным полем, 
// сохраняя при этом неизменными остальные поля. Это может помочь сделать код более читаемым и экономить память.
//Т.е. если есть множество полей, и при изменении одного мы не создаем новый экземпляр и не копируем старые поля, которые не изменились
  DocumentTableState copyWith({
    DocumentTableStatus Function()? status,
    List<Document> Function()? documents,
    List<Document> Function()? filteredDocuments,
    Document? Function()? lastDeletedDocument,
    List<Document> Function()? documentsSelected,
    List<DocumentVersion> Function()? documentsVersionOfSelectedDoc,
    int? parentIndex,
    String? docToFindStr,
    bool? ascending,
    int? columnIndex,
    List<String>? tags,
    List<String>? tagsSelected,
    bool? docNameToShort,
  }) {
    return DocumentTableState(
      status: status != null ? status() : this.status,
      documents: documents != null ? documents() : this.documents,
      filteredDocuments: filteredDocuments != null ? filteredDocuments() : this.filteredDocuments,
      lastDeletedDocument: lastDeletedDocument != null
          ? lastDeletedDocument()
          : this.lastDeletedDocument,
      documentsSelected: documentsSelected != null
          ? documentsSelected()
          : this.documentsSelected,
      documentsVersionOfSelectedDoc: documentsVersionOfSelectedDoc != null
          ? documentsVersionOfSelectedDoc()
          : this.documentsVersionOfSelectedDoc,
      parentIndex: parentIndex ?? this.parentIndex,
      docToFindStr: docToFindStr ?? this.docToFindStr,
      ascending: ascending ?? this.ascending,
      columnIndex: columnIndex ?? this.columnIndex,
      tags:tags ?? this.tags,
      tagsSelected: tagsSelected ?? this.tagsSelected,
      docNameToShort: docNameToShort ?? this.docNameToShort,
    );
  }

  // Код является реализацией метода props из класса Equatable, который используется для определения того, какие поля класса являются равными друг другу.
  @override
  List<Object?> get props => [
        status,
        documents,
        filteredDocuments,
        lastDeletedDocument,
        documentsSelected,
        documentsVersionOfSelectedDoc,
        parentIndex,
        docToFindStr,
        ascending,
        columnIndex,
        tags,
        tagsSelected,
        docNameToShort,
      ];
}
