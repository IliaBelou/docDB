import '/src/models/document.dart';
import '../models/document_version.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '/src/global.dart';
import 'package:intl/src/intl/date_format.dart';

class DocumentProvider {

  // Получить документы из базы
  Future<List<Document>> getDocuments( 
      {String? byNameContainsString = '',
      DateTime? byDateAfter  ,
      DateTime? byDateBefore,
      int? maxDocsInRequest}) async {
    try {
      int maxDocsInRequestQuery = maxDocsInRequest ?? 30;
      String byDateAfterString = DateFormat(dateAndTimeFormat).format(byDateAfter ?? DateTime(2023,1,1,1,1));
      String byDateBeforeString = DateFormat(dateAndTimeFormat).format(byDateBefore ??  DateTime.now());
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(pathToDb);
      String whereQuery = ''' where document.name like '$byNameContainsString%'  
      AND document.create_date >= date('$byDateAfterString')
      AND document.create_date < date('$byDateBeforeString')
      Limit $maxDocsInRequestQuery
      ''';
      String rawQuery = '''SELECT document.document_id,
                document.name,
                document.create_date,
                employee.Employee_name,
                docvers.version,
                document.parent_document_name
              FROM document
                  left join employee ON document.employee_id = employee.employee_id
                  left join docvers on document.docvers_id = docvers.docvers_id
              $whereQuery ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return Document.fromMap(maps[i]);
      });
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Проверить существование документа в базе
  Future<bool> checkDocumentExist(String documentName) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(pathToDb);

      var rawQuery =
          'SELECT EXISTS(SELECT * FROM document d  WHERE name = \'$documentName\') As value  ';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return (maps[0]['value'] == 1);
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Получить документ по имени
  Future<Document> getDocument(String documentName) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(pathToDb);

      var rawQuery =
          'SELECT document.document_id,document.name,document.create_date,employee.Employee_name , docvers.version, document.parent_document_id from document left join employee ON  document.employee_id = employee.employee_id left join docvers on document.docvers_id = docvers.docvers_id Where WHERE name = \'$documentName\'  ';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return Document.fromMap(maps[i]);
      }).first;
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Получить последнюю версию документа
  Future<DocumentVersion> getDocumentLatestVersion(String documentName) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(pathToDb);

      var rawQuery =
          'SELECT d.docvers_id ,d.create_date ,d2.name ,d.version ,d.approved_flag ,d.approved_emloyee_id ,d."path" ,d.parent_docvers_id ,d.info from docvers d Left join document d2 On d.document_id = d2.document_id WHERE  d2.name = \'$documentName\'';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return DocumentVersion.fromMap(maps[i]);
      }).first;
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Добавить документ в базу
  Future<void> addDocument(Document document) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(pathToDb);
      var rawQuery = '''INSERT into document (
        name,
        create_date,
        employee_id,
        docvers_id,
        parent_document_name
    )
Values (
         '${document.name}','${document.createDate}',(SELECT e.employee_id From employee e  Where e.Employee_name = '${document.documentOwner}'),0,'${document.parentDocumentName}')''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> addDocumentVersion(DocumentVersion documentVersion) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(pathToDb);

      var rawQuery = '''INSERT into docvers (
        create_date,
        document_id,
        version,
        approved_flag,
        approved_emloyee_id,
        path,
        parent_docvers_id,
        info
    )
Values (
         '${documentVersion.createDate}',(SELECT d.document_id  From document d  Where d.name  = '${documentVersion.name}' ),
          '${documentVersion.version}',
           ${documentVersion.approvedFlag},
            (SELECT employee_id FROM employee Where Employee_name = '${documentVersion.approvedEmployeeName}') ,
             '${documentVersion.path}',
             (SELECT parent_docvers_id FROM docvers Where version = '${documentVersion.parentVersion}') ,
             '${documentVersion.info}')''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }
}
