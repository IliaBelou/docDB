import 'package:equatable/equatable.dart';
// Модель для документа
//использование final для полей  и const конструкторов делает класс immutable(неизменяемым)
class Document extends Equatable {
  const Document({required this.documentId, 
                  required this.name, 
                  required this.createDate,
                  required this.documentOwner,
                  required this.docvers,
                  required this.parentDocumentName,
                  required this.expectedCompletionDate,
                  required this.isCompleted,
                  required this.accessLevel,
                  required this.lastChangedDate,
                  required this.companyName,
                  });

  final int? documentId ;
  final String? name;
  final String? createDate;
  final String? documentOwner;
  final String? docvers;
  final String? parentDocumentName;
  final String? expectedCompletionDate;
  final bool? isCompleted;
  final int? accessLevel;
  final String? lastChangedDate;
  final String? companyName;
  
   factory Document.fromMap(Map<String, dynamic> map) {
    return Document(documentId: map['document_id'], 
    name: map['name'],
    createDate: map['create_date'],
    documentOwner: map['Employee_name'],
    docvers: map['version'],
    parentDocumentName: map['parent_document_name'],
    expectedCompletionDate: map['expected_Completion_date'],
    isCompleted: ((map['isCompleted'] == 0 || map['isCompleted']== null ) ? false : true),
    accessLevel: map['access_level'],
    lastChangedDate: map['lastChangedDate'],
    companyName: map['company_name']);
  }

Document copyWith({
    int? documentId,
    String?  name,
    String?  createDate,
    String?  documentOwner,
    String?  docvers,
    String? parentDocumentName,
    String? expectedCompletionDate,
    bool? isCompleted,
    int? accessLevel,
    String? lastChangedDate,
    String? companyName,
  }) {
    return Document(
      documentId: documentId ?? this.documentId,
      name: name ?? this.name,
      createDate: createDate ?? this.createDate,
      documentOwner: documentOwner ?? this.documentOwner,
      docvers: docvers ?? this.docvers,
      parentDocumentName: parentDocumentName ?? this.parentDocumentName,
      expectedCompletionDate: expectedCompletionDate ?? this.expectedCompletionDate,
      isCompleted: isCompleted ?? this.isCompleted,
      accessLevel: accessLevel ?? this.accessLevel,
      lastChangedDate: lastChangedDate ?? this.lastChangedDate,
      companyName: companyName ?? this.companyName,
    );
  }
// Код является реализацией метода props из класса Equatable, который используется для определения того, какие поля класса являются равными друг другу.
// В данном случае, метод props возвращает список объектов, который содержит значения полей _documentId, _name, _createDate, _documentOwner,_docvers. 
// Если какое-то из этих значений изменится, 
// то объект класса Document будет считаться отличным от предыдущего объекта.
// Это необходимо для использования класса Document в состоянии блока Bloc и сравнения предыдущего и текущего состояния. 
// Если предыдущее и текущее состояния равны, то это означает, что не нужно вызывать перерисовку интерфейса, что помогает улучшить производительность приложения.
// Пример:
// void main() {
//   User user = User('jitsm555');
//   print(user == User('jitsm555')); // Output: false - потому что hashcode внутри разный, хотя все поля совпадают
// }

// class User {
//   final String name;

//   User(this.name);
// }
// Equtable перезагружает == и hashcode, если его не использовать, то придется делать это самому.
// также в props указываем поля, по которым будем проводить сравнение.
//Т.е. через Equtable убираем ненужные перестроения виджета (без него, даже если получили одинаковые данные, hashcode внутри все равно изменится и будет запущена перестройка )
  @override
  List<Object?> get props => [documentId, name, createDate, documentOwner,docvers,parentDocumentName,expectedCompletionDate,isCompleted,accessLevel,lastChangedDate,companyName];

}