part of 'document_versions_dialog_bloc.dart';

enum DocumentVersionDialogStatus { initial, loading, success, failure }

class DocumentVersionDialogState extends Equatable {
  //Конструктор
  const DocumentVersionDialogState({
    this.status = DocumentVersionDialogStatus.initial,
    this.documentsVersions = const [],
    this.newVersionInRepo = false,
    this.newVersionLastModified = "",
  });

  // Какие параметры хранит состояние
  final DocumentVersionDialogStatus status;
  final List<DocumentVersion> documentsVersions;
  final bool newVersionInRepo;
  final String newVersionLastModified;

//////////////////////////////////////////////CopyWith//////////////////////////////////////////////////////////
// Q: Зачем нужен метод CopyWith?
// A: Метод позволяет создать копию объекта DocumentVersionDialogState с возможностью изменения только нужных полей, не трогая значения остальных полей.
//    Т.е. мы избавляем от необходимости вручную создавать новый класс, и копировать туда старые значения полей, которые мы не меняем.

// Q: Почему функция принимает в качестве аргументов функцию  - DocumentVersionDialogStatus Function()? status, что значит знак вопроса и скобки {}
// A: Параметры заклюенные в {} являются необязательными, знак вопроса означает, что значение параметра может принимать NULL.
//  DocumentVersionDialogStatus Function()? status и List<Document> Function()? documents являются необязательными параметрами, которые могут быть переданы методу.
//  Они принимают функции, которые возвращают новые значения для соответствующих полей объекта DocumentVersionDialogState.

// Q: Как выглядит вызов CopyWith  в таком виде?
// A:
//  Испольвание copyWith в таком виде выглядит так:
//  emit(state.copyWith(
//           status:() => DocumentVersionDialogStatus.success,
//           documents: () => documentsModel,
//         ));
// где () => DocumentVersionDialogStatus.success ананонимная функция, которая возвращает documentTableStatus.success

// status() : this.status и documents() : this.documents - это условные операторы, которые проверяют, были ли переданы новые значения для
// соответствующих полей. Если было передано новое значение, то используется оно, иначе используется текущее значение поля.

//Испольвание copyWith в таком виде выглядит так:
// emit(state.copyWith(
//           status:() => DocumentVersionDialogStatus.success,
//           documents: () => documentsModel,
//         ));
// где () => DocumentVersionDialogStatus.success ананонимная функция, которая возвращает ocumentTableStatus.success

//Такое построение CopyWith позволяет передавать null в поля в качестве аргумента(в этом случае новое значение копии сделанной CopyWith будет равна старой)
// Например, если вызвать метод copyWith() и передать новое значение для поля status, то будет создана копия объекта DocumentVersionDialogState, в которой
// поле status будет иметь новое значение. Если для поля documents новое значение не будет передано, то в копии объекта DocumentVersionDialogState оно будет
// равно текущему значению поля в исходном объекте.
// Использование метода copyWith в паттерне BLoC позволяет создавать измененные копии объектов состояний (state)
// без необходимости создания новых экземпляров вручную каждый раз при изменении какого-либо поля состояния.

// Вместо этого, с помощью copyWith можно создать новый экземпляр состояния с измененным полем,
// сохраняя при этом неизменными остальные поля. Это может помочь сделать код более читаемым и экономить память.
//Т.е. если есть множество полей, и при изменении одного мы не создаем новый экземпляр и не копируем старые поля, которые не изменились
  DocumentVersionDialogState copyWith({
    DocumentVersionDialogStatus Function()? status,
    List<DocumentVersion> Function()? documentsVersionOfSelectedDoc,
    bool Function()? newVersionInRepo,
    String Function()? newVersionLastModified,
  }) {
    return DocumentVersionDialogState(
      status: status != null ? status() : this.status,
      documentsVersions: documentsVersionOfSelectedDoc != null
          ? documentsVersionOfSelectedDoc()
          : this.documentsVersions,
      newVersionInRepo: newVersionInRepo != null ? newVersionInRepo() : this.newVersionInRepo,
      newVersionLastModified: newVersionLastModified != null ? newVersionLastModified() : this.newVersionLastModified,
    );
  }

  // Код является реализацией метода props из класса Equatable, который используется для определения того, какие поля класса являются равными друг другу.
  @override
  List<Object?> get props => [
        status,
        documentsVersions,
        newVersionInRepo,
        newVersionLastModified,
      ];
}
