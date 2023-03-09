import '/src/models/document.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DocumentProvider {
    // Асинхронный запрос данных из базы
    Future<List<Document>> getDataFromDb() async {
      String pathToDb = r'C:\VS projects\Flutter\DBs\SQlite\docDB\doc_dbDatabase.db';
      
      try {
        var databaseFactory = databaseFactoryFfi;
        var db = await databaseFactory.openDatabase(pathToDb);

      final List<Map<String, dynamic>> maps = await db.rawQuery(r'SELECT document.document_id,document.name,document.create_date,employee.Employee_name , docvers.version from document left join employee ON  document.employee_id = employee.employee_id left join docvers on document.docvers_id = docvers.docvers_id '
      ).whenComplete(() => db.close());
        return List.generate(maps.length, (i) {
          return Document.fromMap(maps[i]);
      });
      } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
        print('Ошибка при открытии или запросе в базу данных базы данных: $e');
        throw Exception(e);
      } 
  }
}