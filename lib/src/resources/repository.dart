import 'dart:async';
import '/src/models/document.dart';
import '/src/resources/document_provider.dart';

class Repository {
  // Repository class is the central point from where the data will flow to the BLOC
  final documentProvider = DocumentProvider();

  Future<List<Document>> getDataFromDbDocument() => documentProvider.getDataFromDb();
}