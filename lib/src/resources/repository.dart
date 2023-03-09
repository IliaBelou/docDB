import 'dart:async';
import '/src/models/document.dart';
import '/src/resources/document_provider.dart';
import '/src/models/employee.dart';
import '/src/resources/employee_provider.dart';

class Repository {
  // Repository class is the central point from where the data will flow to the BLOC
  //Document
  final documentProvider = DocumentProvider();

  Future<List<Document>> getDataFromDbDocument() => documentProvider.getDataFromDb();
  //Employee
  final employeeProvider = EmployeeProvider();

  Future<List<Employee>> getDataFromDbEmployee() => employeeProvider.getDataFromDb();

}