part of 'document_table_bloc.dart';


enum DocumentTableStatus { initial, loading, success, failure }

class DocumentTableState extends Equatable {
  const DocumentTableState({
    this.status = DocumentTableStatus.initial,
    this.documents = const [],
    // this.filter = DocumentTableFilter.all,
    this.lastDeletedDocument, 
    this.documentsSelected = const [],
  });

  // Какие параметры хранит состояние
  final DocumentTableStatus status;
  final List<Document> documents;
  // final DocumentTableFilter filter;
  final Document? lastDeletedDocument;
  final List<Document> documentsSelected;


  // Iterable<Document> get filteredTodos => filter.applyAll(Document);

// Метод позволяет создать копию объекта DocumentTableState с возможностью изменения некоторых полей.

// DocumentTableStatus Function()? status и List<Document> Function()? documents являются необязательными параметрами, которые могут быть переданы методу. 
// Они принимают функции, которые возвращают новые значения для соответствующих полей объекта DocumentTableState.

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
    Document? Function()? lastDeletedDocument,
    List<Document> Function()? documentsSelected,
  }) {
    return DocumentTableState(
      status: status != null ? status() : this.status,
      documents: documents != null ? documents() : this.documents,
      lastDeletedDocument:
          lastDeletedDocument != null ? lastDeletedDocument() : this.lastDeletedDocument,
      documentsSelected: documentsSelected != null ? documentsSelected() : this.documentsSelected,
    );
  }

  
  @override
  List<Object?> get props => [
        status,
        documents,
        lastDeletedDocument,
        documentsSelected,
      ];
}
