import 'package:rxdart/rxdart.dart';
import '/src/models/document.dart';
import '/src/resources/repository.dart';

class DocumentBloc {
  final _repository = Repository();
  final _documentFetcher = PublishSubject<List<Document>>();
  
  //3.Через поток и StreamBuilder<List<Document>> обновляется UI 
  Stream<List<Document>> get allDocuments => _documentFetcher.stream;
  //Events
  //1.UI вызывает метод fetchAllDocuments для получения данных.
  fetchAllDocuments() async {
    List<Document> documentsModel = await _repository.getDataFromDbDocument();
    //2.В поток добавляются данные, если запрос успешен.
    _documentFetcher.sink.add(documentsModel);
  }

  dispose() {
    _documentFetcher.close();
  }
}

final bloc = DocumentBloc();