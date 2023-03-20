import 'package:equatable/equatable.dart';
// Модель для документа
//использование final для полей  и const конструкторов делает класс immutable(неизменяемым)
class Document extends Equatable {
  final int _documentId ;
  final String _name;
  final String _createDate;
  final String _documentOwner;
  final String _docvers;

  int get documentId => _documentId;
  String get name => _name;
  String get createDate => _createDate;
  String get documentOwner => _documentOwner;
  String get docvers => _docvers;

  const Document(this._documentId, this._name, this._createDate,this._documentOwner,this._docvers);

   factory Document.fromMap(Map<String, dynamic> map) {
    return Document(map['document_id'], map['name'], map['create_date'], map['Employee_name'],map['version']);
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
  List<Object> get props => [_documentId, _name, _createDate, _documentOwner,_docvers];

}