import 'package:rxdart/rxdart.dart';
import '/src/models/document.dart';
import '/src/resources/repository.dart';

class DocumentBloc {
  final _repository = Repository();
  final _documentFetcher = PublishSubject<List<Document>>();
  
  //3.Через поток и StreamBuilder<List<Document>> обновляется UI 
  Stream<List<Document>> get allDocuments => _documentFetcher.stream.handleError((error) {
  _documentFetcher.addError(error);
  });
  //Events
  //1.UI вызывает метод fetchAllDocuments для получения данных.
  fetchAllDocuments() async {
    try {
        List<Document> documentsModel = await _repository.getDataFromDbDocument();
        //2.В поток добавляются данные, если запрос завершился успешно
        _documentFetcher.sink.add(documentsModel);
    } catch (error) {
        //2.Или ошибка, если не успешно.
        _documentFetcher.sink.addError(error);
    }
  }

  dispose() {
    _documentFetcher.close();
  }
}

final bloc = DocumentBloc();