import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'document_table_event.dart';
part 'document_table_state.dart';

class DocumentTableBloc extends Bloc<DocumentTableEvent, DocumentTableState> {
  DocumentTableBloc() : super(DocumentTableInitial()) {
    on<DocumentTableEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
