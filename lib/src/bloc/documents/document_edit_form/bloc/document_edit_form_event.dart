part of 'document_edit_form_bloc.dart';

abstract class DocumentEditFormEvent extends Equatable {
  const DocumentEditFormEvent();

  @override
  List<Object> get props => [];
}

class DocumentEditFormIsDocExist extends DocumentEditFormEvent {
  const DocumentEditFormIsDocExist(this.docName);

  final String docName;
}

class DocumentEditFormAddDoc extends DocumentEditFormEvent {
  const DocumentEditFormAddDoc();

}

class DocumentEditFormAddDocVersion extends DocumentEditFormEvent {
  const DocumentEditFormAddDocVersion();

}

class DocumentEditFormGetDoc extends DocumentEditFormEvent {
  const DocumentEditFormGetDoc(this.docName);

  final String docName;
}

class DocumentEditFormGetLatestDocVersion extends DocumentEditFormEvent {
  const DocumentEditFormGetLatestDocVersion(this.docName);

  final String docName;
}

class DocumentEditFormDocNameChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocNameChanged(this.docName);

  final String docName;

  @override
  List<Object> get props => [docName];
}

class DocumentEditFormDocVersionPathChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionPathChanged(this.docVersionPath);

  final String docVersionPath;

  @override
  List<Object> get props => [docVersionPath];
}

class DocumentEditFormDocCreateDateChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocCreateDateChanged(this.docCreateDate);

  final String docCreateDate;

  @override
  List<Object> get props => [docCreateDate];
}

class DocumentEditFormDocParentNameChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocParentNameChanged(this.docParentName);

  final String docParentName;

  @override
  List<Object> get props => [docParentName];
}


class DocumentEditFormDocVersionChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionChanged(this.docVersion);

  final String docVersion;

  @override
  List<Object> get props => [docVersion];
}

class DocumentEditFormDocOwnerChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocOwnerChanged(this.docOwner);

  final String docOwner;

  @override
  List<Object> get props => [docOwner];
}

class DocumentEditFormInit extends DocumentEditFormEvent {
  const DocumentEditFormInit();

}



