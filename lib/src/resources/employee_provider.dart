import '/src/models/employee.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class EmployeeProvider {
    // Асинхронный запрос данных из базы
    Future<List<Employee>> getDataFromDb() async {
      String pathToDb = r'C:\VS projects\Flutter\DBs\SQlite\docDB\doc_dbDatabase.db';
      
      try {
        var databaseFactory = databaseFactoryFfi;
        var db = await databaseFactory.openDatabase(pathToDb);

      final List<Map<String, dynamic>> maps = await db.rawQuery(r'Select employee.Employee_name ,employee.AccessLvl ,employee.PasswordHash From employee'
      ).whenComplete(() => db.close());
        return List.generate(maps.length, (i) {
          return Employee.fromMap(maps[i]);
      });
      } catch (e) {
      //ToDo:Обработать исключения, вывести в лог
        print('Ошибка при открытии или запросе в базу данных базы данных: $e');
        throw Exception(e);
      } 
  }
}