import 'package:equatable/equatable.dart';
// Модель для документа
//использование final для полей  и const конструкторов делает класс immutable(неизменяемым)
class DocumentVersion extends Equatable {
  final int? _docversId;
  final String? _createDate;
  final String? _name ;
  final String? _version;
  final int? _approvedFlag;
  final String? _approvedEmployeeName;
  final String? _path;
  final String? _parentVersion;
  final String? _info;
  final String? _creatorEmployee;

  int? get docversId => _docversId;
  String? get createDate => _createDate;
  String? get name => _name;
  String? get version => _version;
  int? get approvedFlag => _approvedFlag;
  String? get approvedEmployeeName => _approvedEmployeeName;
  String? get path => _path;
  String? get parentVersion => _parentVersion;
  String? get info => _info;
  String? get creatorEmployee => _creatorEmployee;


  const DocumentVersion(this._docversId, 
                  this._createDate, 
                  this._name,
                  this._version,
                  this._approvedFlag,
                  this._approvedEmployeeName,
                  this._path,
                  this._parentVersion,
                  this._info,
                  this._creatorEmployee);

   factory DocumentVersion.fromMap(Map<String, dynamic> map) {
    return DocumentVersion(map['docvers_id'], 
    map['create_date'], 
    map['document_name'], 
    map['version'],
    map['approved_flag'],
    map['approved_employee_name'],
    map['path'],
    map['parent_docvers'],
    map['info'],
    map['creatorEmployee']);
  }

  DocumentVersion copyWith({
    int? docversId,
    String? createDate,
    String? name,
    String? version,
    int? approvedFlag,  
    String? approvedEmployeeName,
    String? path,
    String? parentVersion,
    String? info,
    String? creatorEmployee,
  }) {
    return DocumentVersion(
      docversId ?? this.docversId,
      createDate ?? this.createDate,
      name ?? this.name,
      version ?? this.version,
      approvedFlag ?? this.approvedFlag,
      approvedEmployeeName ?? this.approvedEmployeeName,
      path ?? this.path,
      parentVersion ?? this.parentVersion,
      info ?? this.info,
      creatorEmployee ?? this.creatorEmployee
    );
  }

  @override
  List<Object?> get props => [_docversId, _createDate,_name, _version,_approvedFlag,_approvedEmployeeName,_path,_parentVersion,_info,_creatorEmployee];

}