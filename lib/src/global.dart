import 'dart:convert';
import 'dart:io';

var config = Config();

class Config {
  String projectName;
  String pathToDb;
  String pathToDb1 ; // = r'C:\VS projects\Flutter\DBs\SQlite\docDB\doc_dbDatabase.db'
  String projectName1 ; // = r'ИСБУ-23900'
  String pathToDb2;
  String projectName2;
  String dateAndTimeFormat ; //= 'yyyy-MM-dd HH:mm:ss'
  String fileFolder ; //= r'C:\VS projects\Flutter\DocDB\files\'

  Config({
    this.projectName = '',
    this.pathToDb = '',
    this.pathToDb1 = '',
    this.projectName1 = '',
    this.pathToDb2 = '',
    this.projectName2 = '',
    this.dateAndTimeFormat = '',
    this.fileFolder = '',
  });


  factory Config.fromJson(Map<String, dynamic> json) {
    return Config(
      pathToDb: json['pathToDb'],
      projectName: json['projectName'],
      pathToDb1: json['pathToDb1'],
      projectName1: json['projectName1'],
      pathToDb2: json['pathToDb2'],
      projectName2: json['projectName2'],
      dateAndTimeFormat: json['dateAndTimeFormat'],
      fileFolder: json['fileFolder'],
    );
  }

  static Future<Config> fromFile() async {
    print(Directory.current);
    final file = File(r'config\config.json.txt');
    final jsonString = await file.readAsString();
    final jsonMap = json.decode(jsonString);
    return Config.fromJson(jsonMap);
  }
}
