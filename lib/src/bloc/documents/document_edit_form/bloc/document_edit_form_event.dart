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
  const DocumentEditFormAddDocVersion(this.pathToNewDocVersionFile);

  final String pathToNewDocVersionFile;
  
  @override
  List<Object> get props => [pathToNewDocVersionFile];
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

class DocumentEditFormDocExpectedCompletionDateChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocExpectedCompletionDateChanged(this.docExpectedCompetionDate);

  final String docExpectedCompetionDate;

  @override
  List<Object> get props => [docExpectedCompetionDate];
}

class DocumentEditFormDocParentNameChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocParentNameChanged(this.docParentName);

  final String docParentName;

  @override
  List<Object> get props => [docParentName];
}


class DocumentEditFormDocVersionVersionChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionVersionChanged(this.docVersion);

  final String docVersion;

  @override
  List<Object> get props => [docVersion];
}

class DocumentEditFormDocVersionCreateDateChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionCreateDateChanged(this.createDate);

  final String createDate;

  @override
  List<Object> get props => [createDate];
}

class DocumentEditFormDocVersionParentChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionParentChanged(this.parentDocVersion);

  final String parentDocVersion;

  @override
  List<Object> get props => [parentDocVersion];
}

class DocumentEditFormDocVersionInfoChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionInfoChanged(this.docVersionInfo);

  final String docVersionInfo;

  @override
  List<Object> get props => [docVersionInfo];
}

class DocumentEditFormDocVersionCreatorEmployeeChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionCreatorEmployeeChanged(this.creatorEmployee);

  final String creatorEmployee;

  @override
  List<Object> get props => [creatorEmployee];
}

class DocumentEditFormDocVersionDocNameChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocVersionDocNameChanged(this.docVersionDocName);

  final String docVersionDocName;

  @override
  List<Object> get props => [docVersionDocName];
}

class DocumentEditFormDocOwnerChanged extends DocumentEditFormEvent {
  const DocumentEditFormDocOwnerChanged(this.docOwner);

  final String docOwner;

  @override
  List<Object> get props => [docOwner];
}

class DocumentEditFormInit extends DocumentEditFormEvent {
  const DocumentEditFormInit({required this.docName,required  this.docVersionDocName,required  this.docCreateDate,required  this.docVersionCreateDate,required  this.docOwner,required  this.docVersionCreatorEmployee,required  this.docVersionPath,required  this.docExpectedCompletionDate});

  final String docName;
  final String docVersionDocName;
  final String docCreateDate;
  final String docVersionCreateDate;
  final String docOwner;
  final String docVersionCreatorEmployee;
  final String docVersionPath;
  final String docExpectedCompletionDate;


}

class DocumentEditFormCompanyChanged extends DocumentEditFormEvent {
  const DocumentEditFormCompanyChanged(this.company);

  final String company;

  @override
  List<Object> get props => [company];
}






