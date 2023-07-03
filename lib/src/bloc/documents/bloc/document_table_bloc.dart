import 'dart:async';


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:docdb/src/models/document.dart';
import 'package:docdb/src/models/document_version.dart';
import 'package:docdb/src/models/event.dart';
import '/src/global.dart';
import 'package:intl/intl.dart';
import 'package:flutter/src/foundation/print.dart';
import '/src/resources/local_setting.dart';

import 'package:equatable/equatable.dart';
import '/src/resources/repository.dart';

part 'document_table_event.dart';
part 'document_table_state.dart';

class DocumentTableBloc extends Bloc<DocumentTableEvent, DocumentTableState> {
  DocumentTableBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const DocumentTableState()) {
    // Перечисляем ивенты
    on<DocumentTableGetAllDocsRequested>(_onGetAllDocsRequested);
    on<DocumentTableDeleted>(_onDocumentDeleted);
    on<DocumentTableDocSelected>(_onDocumentTableDocSelected);
    on<DocumentTableDocUnSelected>(_onDocumentTableDocUnSelected);
    on<DocumentTableGetDocumentVersions>(_onDocumentTableGetDocumentVersions);
    on<DocumentTableFieldChanged>(_onDocumentTableFieldChanged);
    on<DocumentTableSort>(_onDocumentTableSort);
    on<DocumentTableChangeParentIndex>(_onDocumentTableChangeParentIndex);
    on<DocumentTableChangedocToFindStr>(_onDocumentTableChangedocToFindStr);
    on<DocumentTableFilter>(_onDocumentTableFilter);
    on<DocumentTableGetUpdateAllDocsSubscription>(
        onDocumentTableGetUpdateAllDocsSubscription);
    on<DocumentTableChangeSelectedTags>(_onDocumentTableChangeSelectedTags);
    onCreate();
  }

  final Repository _dataRepository;

   @override
  void onEvent(DocumentTableEvent event) {
    super.onEvent(event);
    debugPrint("DocumentTableBloc[$hashCode] event ${event.runtimeType}");
  }

  void onCreate() {
    debugPrint("DocumentTableBloc[$hashCode] created");
  }

   @override
  Future<void> close() {
    debugPrint("DocumentTableBloc[$hashCode] closed");
    return super.close();
  }

  //Вызываем методы _dataRepository, и новые состояния Bloc через emit
  FutureOr<void> _onGetAllDocsRequested(DocumentTableGetAllDocsRequested event,
      Emitter<DocumentTableState> emit) async {
    //TODO: обработать состояние failure
    parentIndexToInitial(emit);
    await updateTags(emit);
    await updateDocuments(emit);
  }

  void parentIndexToInitial(Emitter<DocumentTableState> emit) {
     emit(state.copyWith(
      parentIndex: -1,
    ));
  }

  Future<void> updateTags(Emitter<DocumentTableState> emit) async {
    List<String> tags = await _dataRepository.getDocumentTags();
    List<String>? selectedTagsMemory = await _dataRepository.loadSelectedDocumentTableTags();
    emit(state.copyWith(tags: tags, tagsSelected: selectedTagsMemory));
  }

  Future<void> updateDocuments(Emitter<DocumentTableState> emit) async {
    emit(state.copyWith(status: () => DocumentTableStatus.loading));
    SortParameters sortParameters = await _dataRepository.loadSortParametersDocumentTable();
        emit(state.copyWith(
      ascending: sortParameters.ascending,
      columnIndex: sortParameters.columnIndex
    ));
    List<Document> documentsModel = await _dataRepository.getDocuments(byTags: state.tagsSelected);
    List<Document> sortedDocuments = documentsModel;
    sortDocuments(sortedDocuments, state.ascending, state.columnIndex);
    emit(state.copyWith(
      status: () => DocumentTableStatus.success,
      documents: () => documentsModel,
      filteredDocuments: () =>
          filterDocuments(sortedDocuments, state.docToFindStr),
    ));
  }

  FutureOr<void> _onDocumentDeleted(
      DocumentTableDeleted event, Emitter<DocumentTableState> emit) async {
    emit(state.copyWith(status: () => DocumentTableStatus.loading));
    await _dataRepository.deleteDocumentVersions(event.document.name ?? ' ');
    await _dataRepository.deleteDocument(event.document.name ?? ' ');
    await _dataRepository.deleteDocumentFolder(event.document.name ?? ' ');
    await documentEditFormAddEventToEventTable(
            emit,
            Event(
                eventId: 0,
                createDate: DateFormat(config.dateAndTimeFormat).format(DateTime.now()),
                eventType: "Документ удален",
                info: "[Документ удален] ${event.document.name}",
                attachedDocumentName: event.document.name,
                attachedDocumentVersion: "",
                nextEvent: '',
                prevEvent: '',
                companyName: event.document.companyName,
                creatorEmployeeName: config.lastLoginName));
    await updateDocuments(emit);
  }

  FutureOr<void> _onDocumentTableDocSelected(
      DocumentTableDocSelected event, Emitter<DocumentTableState> emit) {
    if (!state.documentsSelected.contains(event.doc)) {
      List<Document> docs = List.from(state.documentsSelected);
      docs.add(event.doc);
      emit(state.copyWith(documentsSelected: () => docs));
    }
  }

  FutureOr<void> _onDocumentTableDocUnSelected(
      DocumentTableDocUnSelected event, Emitter<DocumentTableState> emit) {
    if (state.documentsSelected.contains(event.doc)) {
      List<Document> docs = List.from(state.documentsSelected);
      docs.remove(event.doc);
      emit(state.copyWith(documentsSelected: () => docs));
    }
  }

  FutureOr<void> _onDocumentTableGetDocumentVersions(
      DocumentTableGetDocumentVersions event,
      Emitter<DocumentTableState> emit) async {
    List<DocumentVersion> documentVesions =
        await _dataRepository.getDocumentVersions(event.docName);
    emit(state.copyWith(documentsVersionOfSelectedDoc: () => documentVesions));
  }

  FutureOr<void> _onDocumentTableFieldChanged(
      DocumentTableFieldChanged event, Emitter<DocumentTableState> emit) async {
    if (await _dataRepository.checkDocumentExist(event.documentName) == true) {
      //emit(state.copyWith(status: () => DocumentTableStatus.loading));
      Document actualDocument =
          await _dataRepository.getDocument(event.documentName);
      switch (event.fieldName) {
        case 'isCompleted':
          bool newValue = true;
          if (event.newFieldValue == '0') {
            newValue = false;
          }
          Document newDocumentValue =
              actualDocument.copyWith(isCompleted: newValue);
          await _dataRepository.updateDocument(newDocumentValue);
          int index = state.documents
              .indexWhere(((element) => element.name == newDocumentValue.name));
          List<Document> newDocuments = state.documents.toList();
          int indexFiltered = state.filteredDocuments
              .indexWhere(((element) => element.name == newDocumentValue.name));
          List<Document> newFilteredDocuments =
              state.filteredDocuments.toList();
          newDocuments[index] = newDocumentValue;
          newFilteredDocuments[indexFiltered] = newDocumentValue;
          emit(state.copyWith(
            documents: () => newDocuments,
            filteredDocuments: () => newFilteredDocuments,
          ));
          break;
        default:
      }
      emit(state.copyWith(status: () => DocumentTableStatus.success));
    }
  }

  FutureOr<void> _onDocumentTableSort(
      DocumentTableSort event, Emitter<DocumentTableState> emit) {
    emit(state.copyWith(status: () => DocumentTableStatus.loading));
    parentIndexToInitial(emit);
    _dataRepository.saveSortParametersDocumentTable(SortParameters(event.ascending, event.columnIndex));
    switch (event.columnIndex) {
      case 0:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted
              .sort((a, b) => (a.documentId ?? 0).compareTo(b.documentId ?? 0));
        } else {
          documentsSorted.sort(
              (a, b) => -(a.documentId ?? 0).compareTo(b.documentId ?? 0));
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;
      case 1:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted
              .sort((a, b) => (a.name ?? ' ').compareTo(b.name ?? ''));
        } else {
          documentsSorted
              .sort((a, b) => -(a.name ?? ' ').compareTo(b.name ?? ''));
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;
      case 2:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted.sort(
              (a, b) => (a.createDate ?? ' ').compareTo(b.createDate ?? ''));
        } else {
          documentsSorted.sort(
              (a, b) => -(a.createDate ?? ' ').compareTo(b.createDate ?? ''));
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;
      case 3:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted.sort((a, b) => (a.expectedCompletionDate ?? ' ')
              .compareTo(b.expectedCompletionDate ?? ''));
        } else {
          documentsSorted.sort((a, b) => -(a.expectedCompletionDate ?? ' ')
              .compareTo(b.expectedCompletionDate ?? ''));
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;
      case 4:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted.sort((a, b) => (a.lastChangedDate ?? ' ')
              .compareTo(b.lastChangedDate ?? ''));
        } else {
          documentsSorted.sort((a, b) => -(a.lastChangedDate ?? ' ')
              .compareTo(b.lastChangedDate ?? ''));
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;        
      case 5:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted.sort((a, b) {
            if (a.isCompleted == true && b.isCompleted == false) {
              return 1;
            } else if (a.isCompleted == false && b.isCompleted == true) {
              return -1;
            } else {
              return 0;
            }
          });
        } else {
          documentsSorted.sort((a, b) {
            if (a.isCompleted == true && b.isCompleted == false) {
              return -1;
            } else if (a.isCompleted == false && b.isCompleted == true) {
              return 1;
            } else {
              return 0;
            }
          });
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;
      case 6:
        List<Document> documentsSorted = state.filteredDocuments;
        if (event.ascending) {
          documentsSorted.sort((a, b) =>
              (a.documentOwner ?? ' ').compareTo(b.documentOwner ?? ''));
        } else {
          documentsSorted.sort((a, b) =>
              -(a.documentOwner ?? ' ').compareTo(b.documentOwner ?? ''));
        }
        emit(state.copyWith(
          documents: () => documentsSorted,
        ));
        break;
      default:
    }
    emit(state.copyWith(
        status: () => DocumentTableStatus.success,
        ascending: event.ascending,
        columnIndex: event.columnIndex));
  }

  FutureOr<void> _onDocumentTableChangeParentIndex(
      DocumentTableChangeParentIndex event, Emitter<DocumentTableState> emit) {
    int parentIndex = state.filteredDocuments.indexWhere((element) =>
        element.name ==
        (state.filteredDocuments[event.indexPressed].parentDocumentName ?? ''));
    emit(state.copyWith(
      parentIndex: parentIndex,
    ));

  }

  FutureOr<void> _onDocumentTableChangedocToFindStr(
      DocumentTableChangedocToFindStr event, Emitter<DocumentTableState> emit) {
    emit(state.copyWith(
      docToFindStr: event.docToFindStr,
    ));
  }

  FutureOr<void> _onDocumentTableFilter(
      DocumentTableFilter event, Emitter<DocumentTableState> emit) {
    List<Document> documentsFiltered = state.documents
        .where((item) => item.name!.contains(state.docToFindStr))
        .toList();

    emit(state.copyWith(
      filteredDocuments: () => documentsFiltered,
    ));
  }

  FutureOr<void> onDocumentTableGetUpdateAllDocsSubscription(
      DocumentTableGetUpdateAllDocsSubscription event,
      Emitter<DocumentTableState> emit) async {
    await emit.forEach<RepositoryEvent>(
      _dataRepository.eventStream,
      onData: (eventName) {
        if (eventName.eventType == RepositoryEventType.updateDocsEvent) {
          add(const DocumentTableGetAllDocsRequested());
          return state;
        } else {
          return state;
        } 
      },
      onError: (_, __) =>
          state.copyWith(status: () => DocumentTableStatus.failure),
    );
  }

  FutureOr<void> documentEditFormAddEventToEventTable(
      Emitter<DocumentTableState> emit, Event eventToCreate) async {
    await _dataRepository.addEvent(eventToCreate);
  }

  FutureOr<void> _onDocumentTableChangeSelectedTags(DocumentTableChangeSelectedTags event, Emitter<DocumentTableState> emit) {
  _dataRepository.saveSelectedDocumentTableTags(event.tagsSelected);
  emit(state.copyWith(
      tagsSelected: event.tagsSelected,
    ));
  }
}

void sortDocuments(
    List<Document> documentsSorted, bool ascending, int columnIndex) {
  switch (columnIndex) {
    case 0:
      if (ascending) {
        documentsSorted
            .sort((a, b) => (a.documentId ?? 0).compareTo(b.documentId ?? 0));
      } else {
        documentsSorted
            .sort((a, b) => -(a.documentId ?? 0).compareTo(b.documentId ?? 0));
      }
      break;
    case 1:
      if (ascending) {
        documentsSorted.sort((a, b) => (a.name ?? ' ').compareTo(b.name ?? ''));
      } else {
        documentsSorted
            .sort((a, b) => -(a.name ?? ' ').compareTo(b.name ?? ''));
      }
      break;
    case 2:
      if (ascending) {
        documentsSorted.sort(
            (a, b) => (a.createDate ?? ' ').compareTo(b.createDate ?? ''));
      } else {
        documentsSorted.sort(
            (a, b) => -(a.createDate ?? ' ').compareTo(b.createDate ?? ''));
      }
      break;
    case 3:
      if (ascending) {
        documentsSorted.sort((a, b) => (a.expectedCompletionDate ?? ' ')
            .compareTo(b.expectedCompletionDate ?? ''));
      } else {
        documentsSorted.sort((a, b) => -(a.expectedCompletionDate ?? ' ')
            .compareTo(b.expectedCompletionDate ?? ''));
      }
      break;
    case 4:
      if (ascending) {
        documentsSorted.sort((a, b) => (a.lastChangedDate ?? ' ')
            .compareTo(b.lastChangedDate ?? ''));
      } else {
        documentsSorted.sort((a, b) => -(a.lastChangedDate ?? ' ')
            .compareTo(b.lastChangedDate ?? ''));
      }
      break;      
    case 5:
      if (ascending) {
        documentsSorted.sort((a, b) {
          if (a.isCompleted == true && b.isCompleted == false) {
            return 1;
          } else if (a.isCompleted == false && b.isCompleted == true) {
            return -1;
          } else {
            return 0;
          }
        });
      } else {
        documentsSorted.sort((a, b) {
          if (a.isCompleted == true && b.isCompleted == false) {
            return -1;
          } else if (a.isCompleted == false && b.isCompleted == true) {
            return 1;
          } else {
            return 0;
          }
        });
      }
      break;
    case 6:
      if (ascending) {
        documentsSorted.sort((a, b) =>
            (a.documentOwner ?? ' ').compareTo(b.documentOwner ?? ''));
      } else {
        documentsSorted.sort((a, b) =>
            -(a.documentOwner ?? ' ').compareTo(b.documentOwner ?? ''));
      }
  }
}

List<Document> filterDocuments(List<Document> docs, String strToFilter) {
  return docs.where((item) => item.name!.contains(strToFilter)).toList();
}
