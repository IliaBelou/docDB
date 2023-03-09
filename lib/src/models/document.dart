

class Document {
  int _documentId ;
  String _name;
  String _createDate;
  String _documentOwner;
  String _docvers;

  int get documentId => _documentId;
  String get name => _name;
  String get createDate => _createDate;
  String get documentOwner => _documentOwner;
  String get docvers => _docvers;

  Document(this._documentId, this._name, this._createDate,this._documentOwner,this._docvers);

   factory Document.fromMap(Map<String, dynamic> map) {
    return Document(map['document_id'], map['name'], map['create_date'], map['Employee_name'],map['version']);
  }


}