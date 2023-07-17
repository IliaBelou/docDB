import '/src/models/document.dart';
import '../models/document_version.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '/src/global.dart';
import 'package:intl/src/intl/date_format.dart';

class DocumentProvider {
  // Получить документы из базы
  Future<List<Document>> getDocuments(
      {String? byNameContainsString = '',
      DateTime? byDateAfter,
      DateTime? byDateBefore,
      List<String>? byTags,
      int? maxDocsInRequest}) async {
    try {
      int maxDocsInRequestQuery = maxDocsInRequest ?? 500;
      String byDateAfterString = DateFormat(config.dateAndTimeFormat)
          .format(byDateAfter ?? DateTime(2023, 1, 1, 1, 1));
      String byDateBeforeString = DateFormat(config.dateAndTimeFormat)
          .format(byDateBefore ?? DateTime.now());
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      String tagsWhereQuery = "";
      if (byTags != null) {
        if (byTags.isNotEmpty) {
          tagsWhereQuery = "AND ( ";
          String tagsList = "";
          for (var element in byTags) {
            tagsList =
                '$tagsList OR (document_model.name like (\'%$element%\')) ';
          }
          tagsList = tagsList.replaceFirst(r'OR', '');
          tagsWhereQuery = '$tagsWhereQuery $tagsList )';
        }
      }
      String whereQuery =
          ''' where ${(byNameContainsString == null) ? "" : "document_model.name like \'%$byNameContainsString%\' AND"}
      document_model.create_date >= DATETIME('$byDateAfterString')
      AND document_model.create_date < DATETIME('$byDateBeforeString')
      ${(byTags == null) ? "" : (byTags.isEmpty ? "" : '$tagsWhereQuery')}  
      Limit $maxDocsInRequestQuery
      ''';
      String rawQuery = '''SELECT *
              FROM document_model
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
      var db = await databaseFactory.openDatabase(config.pathToDb);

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

  // Проверить существование тэга в базе
  Future<bool> checkDocumentFilterExist(String documentFilter) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery =
          'SELECT EXISTS(SELECT * FROM tag t  WHERE tag_value = \'$documentFilter\' AND tag_table = \'document\') As value  ';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return (maps[0]['value'] == 1);
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> deleteDocumentVersions(String documentName) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''DELETE FROM docvers
WHERE docvers_id IN (
        Select docvers.docvers_id
        FROM docvers
        Where docvers.document_id = (
                Select document_id
                From document d
                where d.name = '$documentName'
            )
    )
''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> deleteDocument(String documentName) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''
DELETE FROM document
WHERE document.name = '$documentName'
''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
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
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''SELECT *
              FROM document_model
              Where name = '$documentName' ''';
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

  // Получить версии документа
  Future<List<DocumentVersion>> getDocumentVersions(String documentName,
      {String? byNameContainsString = '',
      int? maxDocsInRequest,
      bool? getLatestByDate}) async {
    try {
      int maxDocsInRequestQuery = maxDocsInRequest ?? 30;
      String whereQuery = ''' 
      where document_name =  '$documentName'
      AND version like '$byNameContainsString%' ''';
      if (getLatestByDate == true) {
        whereQuery =
            '$whereQuery AND create_date = (Select MAX(create_date) from docvers_model';
      }
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''
          Select * 
          From docvers_model
          $whereQuery
          Limit $maxDocsInRequestQuery
        ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return List.generate(maps.length, (i) {
        return DocumentVersion.fromMap(maps[i]);
      });
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> updateDocument(Document newDocumentValue) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''UPDATE document
SET document_id = ${newDocumentValue.documentId}, 
name = '${newDocumentValue.name}',
create_date = '${newDocumentValue.createDate}',
employee_id = (SELECT employee_id FROM employee where  Employee_name = '${newDocumentValue.documentOwner}' ),
parent_document_name = '${newDocumentValue.parentDocumentName}',
expected_Completion_date = '${newDocumentValue.expectedCompletionDate}',
isCompleted = ${newDocumentValue.isCompleted},
access_level = ${newDocumentValue.accessLevel} 
where document.name = '${newDocumentValue.name}' ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Проверить существование документа в базе
  Future<bool> checkDocumentVersionExist(String documentName) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery =
          'SELECT EXISTS(SELECT * FROM docvers_model dm  WHERE document_name = \'$documentName\') As value  ';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return (maps[0]['value'] == 1);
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
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery =
          '''
Select * from docvers_model dm where document_name  = '$documentName' AND version = (SELECT MAX(version) FROM docvers_model where document_name  = '$documentName' )
''';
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

  Future<List<String>> getDocumentTags() async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery =
          ''' Select tag_value From tag where tag_table = 'document' ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
      return maps
          .map((map) => map.values.map((value) => value.toString()).toList())
          .expand((list) => list)
          .toList();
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
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery = '''INSERT into document (
        name,
        create_date,
        employee_id,
        docvers_id,
        parent_document_name,
        expected_Completion_date,
        company_id
    )
Values (
         '${document.name}','${document.createDate}',(SELECT e.employee_id From employee e  Where e.Employee_name = '${document.documentOwner}'),0,'${document.parentDocumentName}','${document.expectedCompletionDate}',(SELECT c.company_id From company c  Where c.company_name = '${document.companyName}'))''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  // Добавить тэг
  Future<void> addDocumentFilter(String documentFilter) async {
    try {
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);
      var rawQuery = '''INSERT into tag (
        tag_value,
        tag_table
    )
Values (
         '$documentFilter', 'document') ''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }

  Future<void> addDocumentVersion(
      DocumentVersion documentVersion, Future<String> pathToFile) async {
    try {
      String pathToFileStr = await pathToFile;
      var databaseFactory = databaseFactoryFfi;
      var db = await databaseFactory.openDatabase(config.pathToDb);

      var rawQuery = '''INSERT into docvers (
        create_date,
        document_id,
        version,
        approved_flag,
        approved_emloyee_id,
        path,
        parent_docvers_id,
        info,
        created_employee_id
    )
Values (
         '${documentVersion.createDate}',(SELECT d.document_id  From document d  Where d.name  = '${documentVersion.name}' ),
          '${documentVersion.version}',
           ${documentVersion.approvedFlag},
            (SELECT employee_id FROM employee Where Employee_name = '${documentVersion.approvedEmployeeName}') ,
             '$pathToFileStr',
             (SELECT parent_docvers_id FROM docvers Where version = '${documentVersion.parentVersion}') ,
             '${documentVersion.info}',
             (SELECT employee_id FROM employee Where Employee_name = '${documentVersion.creatorEmployee}'))''';
      final List<Map<String, dynamic>> maps =
          await db.rawQuery(rawQuery).whenComplete(() => db.close());
    } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
      print('Ошибка при открытии или запросе в базу данных базы данных: $e');
      throw Exception(e);
    }
  }
}
