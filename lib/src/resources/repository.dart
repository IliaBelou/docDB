import 'dart:async';
import '/src/models/document.dart';
import '/src/resources/document_provider.dart';
import '/src/models/employee.dart';
import '/src/resources/employee_provider.dart';

class Repository {
  // Репозиторий обьединяет провайдеры данных. Также здесь пишем логику фильтрации/сортировки данных перед передачей в блок бизнес-логики (blocs).
  //Document
  final documentProvider = DocumentProvider();

  Future<List<Document>> getDataFromDbDocument() => documentProvider.getDataFromDb();
  //Employee
  final employeeProvider = EmployeeProvider();

  Future<List<Employee>> getDataFromDbEmployee() => employeeProvider.getDataFromDb();

}