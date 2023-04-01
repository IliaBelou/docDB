import 'dart:async';
import '/src/models/document.dart';
import '/src/models/document_version.dart';
import '/src/resources/document_provider.dart';
import '/src/models/employee.dart';
import '/src/resources/employee_provider.dart';

class Repository {
  // Репозиторий обьединяет провайдеры данных. Также здесь пишем логику фильтрации/сортировки данных перед передачей в блок бизнес-логики (blocs).
  //Document
  final documentProvider = DocumentProvider();

  Future<List<Document>> getAllDocuments() => documentProvider.getDocuments();
  Future<List<Document>> getDocuments(
          {String? byNameContainsString,
          DateTime? byDateAfter,
          DateTime? byDateBefore,
          int? maxDocsInRequest}) =>
      documentProvider.getDocuments(
          byNameContainsString: byNameContainsString,
          byDateAfter: byDateAfter,
          byDateBefore: byDateAfter,
          maxDocsInRequest: maxDocsInRequest);
  Future<bool> checkDocumentExist(String documentName) =>
      documentProvider.checkDocumentExist(documentName);
  Future<Document> getDocument(String documentName) =>
      documentProvider.getDocument(documentName);
  Future<DocumentVersion> getDocumentLatestVersion(String documentName) =>
      documentProvider.getDocumentLatestVersion(documentName);
  Future<void> addDocument(Document document) =>
      documentProvider.addDocument(document);
  Future<void> addDocumentVersion(DocumentVersion documentVersion) =>
      documentProvider.addDocumentVersion(documentVersion);
  //Employee
  final employeeProvider = EmployeeProvider();

  Future<List<Employee>> getEmployee(String employeeName) =>
      employeeProvider.getEmployeesByName(employeeName);
  Future<List<Employee>> setEmployeePasswordHash(
          String employeeName, String passwordHash) =>
      employeeProvider.setPasswordHashByName(employeeName, passwordHash);
}
