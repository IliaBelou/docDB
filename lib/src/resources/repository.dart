import 'dart:async';
import '/src/models/document.dart';
import '/src/resources/document_provider.dart';
import '/src/models/employee.dart';
import '/src/resources/employee_provider.dart';

class Repository {
  // Репозиторий обьединяет провайдеры данных. Также здесь пишем логику фильтрации/сортировки данных перед передачей в блок бизнес-логики (blocs).
  //Document
  final documentProvider = DocumentProvider();

  Future<List<Document>> getAllDocuments() => documentProvider.getDataFromDb();
  //Employee
  final employeeProvider = EmployeeProvider();

  Future<List<Employee>> getEmployee(String employeeName) => employeeProvider.getEmployeesByName(employeeName);
  Future<List<Employee>> setEmployeePasswordHash(String employeeName,String passwordHash) => employeeProvider.setPasswordHashByName(employeeName,passwordHash);
}