part of 'document_add_form_bloc.dart';

abstract class DocumentAddFormEvent extends Equatable {
  const DocumentAddFormEvent();

  @override
  List<Object> get props => [];
}

class DocumentAddFormIsDocExistRequested extends DocumentAddFormEvent {
  const DocumentAddFormIsDocExistRequested(this.docName);

  final String docName;
}

class DocumentAddFormAddDocRequested extends DocumentAddFormEvent {
  const DocumentAddFormAddDocRequested(this.doc);

  final Document doc;
}

class DocumentAddFormAddDocVersionRequested extends DocumentAddFormEvent {
  const DocumentAddFormAddDocVersionRequested(this.docVersion);

  final DocumentVersion docVersion;
}

class DocumentAddFormGetDocRequested extends DocumentAddFormEvent {
  const DocumentAddFormGetDocRequested(this.docName);

  final String docName;
}

class DocumentAddFormGetLatestDocVersionRequested extends DocumentAddFormEvent {
  const DocumentAddFormGetLatestDocVersionRequested(this.docName);

  final String docName;
}

class DocumentAddFormDocNameChanged extends DocumentAddFormEvent {
  const DocumentAddFormDocNameChanged(this.docName);

  final String docName;

  @override
  List<Object> get props => [docName];
}

class DocumentAddFormPathChanged extends DocumentAddFormEvent {
  const DocumentAddFormPathChanged(this.path);

  final String path;

  @override
  List<Object> get props => [path];
}

class DocumentAddFormDocCreateDateChanged extends DocumentAddFormEvent {
  const DocumentAddFormDocCreateDateChanged(this.createDate);

  final String createDate;

  @override
  List<Object> get props => [createDate];
}

class DocumentAddFormDocParentIdChanged extends DocumentAddFormEvent {
  const DocumentAddFormDocParentIdChanged(this.docParentId);

  final String docParentId;

  @override
  List<Object> get props => [docParentId];
}


class DocumentAddFormDocVersionChanged extends DocumentAddFormEvent {
  const DocumentAddFormDocVersionChanged(this.docVersion);

  final String docVersion;

  @override
  List<Object> get props => [docVersion];
}

class DocumentAddFormInit extends DocumentAddFormEvent {
  const DocumentAddFormInit();

}



