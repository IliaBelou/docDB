import '/src/models/employee.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '/src/global.dart';

class EmployeeProvider {
    // Асинхронный запрос данных из базы
    Future<List<Employee>> getEmployeesByName(String employeeName) async {
      
      try {
        var databaseFactory = databaseFactoryFfi;
        var db = await databaseFactory.openDatabase(config.pathToDb);

      final List<Map<String, dynamic>> maps = await db.rawQuery('Select employee.Employee_name ,employee.role ,employee.PasswordHash From employee Where employee.Employee_name = \'$employeeName\' '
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

    Future<List<Employee>> setPasswordHashByName(String employeeName,String passwordHash) async {
      
      try {
        var databaseFactory = databaseFactoryFfi;
        var db = await databaseFactory.openDatabase(config.pathToDb);

      final List<Map<String, dynamic>> maps = await db.rawQuery('UPDATE employee Set PasswordHash = \'$passwordHash\' where Employee_name = \'$employeeName\' '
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