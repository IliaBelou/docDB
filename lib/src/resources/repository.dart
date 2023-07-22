import 'dart:async';
import '/src/models/document.dart';
import '/src/models/document_version.dart';
import '/src/models/event.dart';
import '/src/models/company.dart';
import '/src/resources/document_provider.dart';
import '/src/resources/event_provider.dart';
import '/src/models/employee.dart';
import '/src/resources/employee_provider.dart';
import '/src/resources/files_repository.dart';
import '/src/resources/local_setting.dart';
import '/src/global.dart';

enum RepositoryEventType {
  updateDocsEvent,
  updateEventsEvent,
  updateDocVersionEvent,
  addEventFromDocCreated,
  addEventFromDocVersionCreated,
  updateEventDependencyGraph,
}

class RepositoryEvent {
  const RepositoryEvent(
      {required this.eventType,
      this.eventInfo = '',
      this.docPayload,
      this.docVersionPayload});
  final RepositoryEventType eventType;
  final String eventInfo;
  final Document? docPayload;
  final DocumentVersion? docVersionPayload;
}

class Repository {
  // Репозиторий обьединяет провайдеры данных. Также здесь пишем логику фильтрации/сортировки данных перед передачей в блок бизнес-логики (blocs).
  //Шина событий
  final streamEventController = StreamController<RepositoryEvent>.broadcast();
  Stream<RepositoryEvent> get eventStream => streamEventController.stream;

  //
  void addEventToBus(RepositoryEvent event) {
    streamEventController.add(event);
  }

  //Сохранение в локальном хранилище
  final localSettingStorage = const LocalSetting();
  //Document
  final documentProvider = DocumentProvider();
  final _filesRepository = FileRepository(pathToRepository: config.fileFolder);

  Future<List<Document>> getAllDocuments() => documentProvider.getDocuments();

  Future<List<Document>> getDocuments(
          {String? byNameContainsString,
          DateTime? byDateAfter,
          DateTime? byDateBefore,
          List<String>? byTags,
          int? maxDocsInRequest}) =>
      documentProvider.getDocuments(
          byNameContainsString: byNameContainsString,
          byDateAfter: byDateAfter,
          byDateBefore: byDateAfter,
          byTags: byTags,
          maxDocsInRequest: maxDocsInRequest);

  Future<bool> checkDocumentExist(String documentName) =>
      documentProvider.checkDocumentExist(documentName);

  Future<Document> getDocument(String documentName) =>
      documentProvider.getDocument(documentName);

  Future<void> addDocument(Document document) =>
      documentProvider.addDocument(document);

  Future<void> deleteDocument(String documentName) =>
      documentProvider.deleteDocument(documentName);

  Future<bool> checkDocumentFilterExist(String documentFilter) =>
      documentProvider.checkDocumentFilterExist(documentFilter);

  Future<void> addDocumentFilter(String documentFilter) =>
      documentProvider.addDocumentFilter(documentFilter);

  Future<List<String>> getDocumentTags() => documentProvider.getDocumentTags();

  void saveSelectedDocumentTableTags(List<String> tags) =>
      localSettingStorage.saveSelectedDocumentTableTags(tags);
  
    void saveSortParametersDocumentTable(SortParameters sortParameters) =>
      localSettingStorage.saveSortParametersDocumentTable(sortParameters);   

  Future<List<String>?> loadSelectedDocumentTableTags() =>
      localSettingStorage.loadSelectedDocumentTableTags();
  
     Future<SortParameters> loadSortParametersDocumentTable() =>
      localSettingStorage.loadSortParametersDocumentTable();

  //DocumentVersion
    Future<bool> checkDocumentAnyVersionExist(String documentName) =>
      documentProvider.checkDocumentVersionExist(documentName);

  Future<void> deleteDocumentVersions(String documentName) =>
      documentProvider.deleteDocumentVersions(documentName);

  Future<void> addDocumentVersion(DocumentVersion documentVersion) =>
      documentProvider.addDocumentVersion(
          documentVersion,
          _filesRepository.addFile(
              documentVersion.path, documentVersion.version));

  Future<List<DocumentVersion>> getDocumentVersions(String documentName,
      {String? byNameContainsString = '',
      int? maxDocsInRequest,
      bool? getLatestByDate}) async {
    List<DocumentVersion> listWithoutBaseRepoPath =
        await documentProvider.getDocumentVersions(documentName,
            byNameContainsString: byNameContainsString,
            maxDocsInRequest: maxDocsInRequest,
            getLatestByDate: getLatestByDate);

    for (var i = 0; i < listWithoutBaseRepoPath.length; i++) {
      var element = listWithoutBaseRepoPath[i];
      DocumentVersion newElement = element.copyWith(
          path: "${_filesRepository.getFileRepoPath()}${element.path}");
      listWithoutBaseRepoPath[i] = newElement;
    }
    return listWithoutBaseRepoPath;
  }

  Future<void> updateDocument(Document newDocumentValue) =>
      documentProvider.updateDocument(newDocumentValue);

  Future<DocumentVersion> getDocumentLatestVersion(String documentName) =>
      documentProvider.getDocumentLatestVersion(documentName);

  //Employee
  final employeeProvider = EmployeeProvider();

  Future<List<Employee>> getEmployee(String employeeName) =>
      employeeProvider.getEmployeesByName(employeeName);
  Future<List<Employee>> setEmployeePasswordHash(
          String employeeName, String passwordHash) =>
      employeeProvider.setPasswordHashByName(employeeName, passwordHash);
  //File Repository
  String getFileRepoPath() => _filesRepository.getFileRepoPath();
  Future<void> deleteDocumentFolder(String documentName) =>
      _filesRepository.deleteDocument(documentName);
  Future<void> changeFileRepositoryPath(String newPath) => _filesRepository.changePathToRepository(newPath);

  //event
  final eventProvider = EventProvider();

  Future<List<Event>> getAllEvents() => eventProvider.getEvents();

  Future<List<Event>> getEvents(
          {String? byInfoContainsString,
          DateTime? byDateAfter,
          DateTime? byDateBefore,
          int? maxDocsInRequest,
          List<String>? byTags,
          String? byEventNotCheckedByUser}) =>
      eventProvider.getEvents(
          byInfoContainsString: byInfoContainsString,
          byDateAfter: byDateAfter,
          byDateBefore: byDateAfter,
          maxEventsInRequest: maxDocsInRequest,
          byTags: byTags,
          byEventNotCheckedByUser: byEventNotCheckedByUser);

  Future<Event> getEvent({String? eventInfo, int? eventId}) =>
      eventProvider.getEvent(eventInfo: eventInfo, eventId: eventId);

  Future<List<Company>> getCompanies({String? byCompanyContainsString}) =>
      eventProvider.getCompanies(
          byCompanyContainsString: byCompanyContainsString);

  Future<List<EventType>> getEventTypes({String? byEventTypeContainsString}) =>
      eventProvider.getEventTypes(
          byEventTypeContainsString: byEventTypeContainsString);

  Future<void> addEvent(Event event) => eventProvider.addEvent(event);

  Future<void> deleteEvent(int eventId) => eventProvider.deleteEvent(eventId);

  Future<void> updateEvent(Event newEventValue) =>
      eventProvider.updateEvent(newEventValue);

  void saveSelectedEventTableTags(List<String> tags) =>
      localSettingStorage.saveSelectedEventTableTags(tags);

  void saveSortParametersEventTable(SortParameters sortParameters) =>
      localSettingStorage.saveSortParametersEventTable(sortParameters);   

  Future<List<String>?> loadSelectedEventTableTags() =>
      localSettingStorage.loadSelectedEventTableTags();

   Future<SortParameters> loadSortParametersEventTable() =>
      localSettingStorage.loadSortParametersEventTable();

  Future<void> addEventFilter(String eventFilter) =>
      eventProvider.addEventFilter(eventFilter);

  Future<List<String>> getEventTags() => eventProvider.getEventTags();

  Future<bool> checkEventFilterExist(String eventFilter) =>
      eventProvider.checkEventFilterExist(eventFilter);
  Future<bool> checkEventExist(String eventInfo) =>
      eventProvider.checkEventExist(eventInfo);

  Future<List<Event>> getDependenciesTree(String eventInfo) =>
      eventProvider.getDependenciesTree(eventInfo);
}
