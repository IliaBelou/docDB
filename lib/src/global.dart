import 'dart:convert';
import 'dart:io';

var config = Config();

class Config {
  String projectName;
  String pathToDb;
  String pathToDb1;
  String projectName1;
  String pathToDb2;
  String projectName2;
  String dateAndTimeFormat;
  String fileFolder;
   String fileFolder1;
    String fileFolder2;
  String? lastLoginName;

  Config({
    this.projectName = '',
    this.pathToDb = '',
    this.pathToDb1 = '',
    this.projectName1 = '',
    this.pathToDb2 = '',
    this.projectName2 = '',
    this.dateAndTimeFormat = '',
    this.fileFolder = '',
    this.lastLoginName = '',
    this.fileFolder1 = '',
    this.fileFolder2 = '',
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
      lastLoginName: json['lastLoginName'],
      fileFolder1: json['fileFolder1'],
      fileFolder2: json['fileFolder2'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pathToDb': pathToDb,
     'projectName': projectName,
     'pathToDb1': pathToDb1,
     'projectName1': projectName1,
     'pathToDb2': pathToDb2,
     'projectName2': projectName2,
     'dateAndTimeFormat': dateAndTimeFormat,
     'fileFolder': fileFolder,
     'lastLoginName': lastLoginName ?? '',
     'fileFolder1' : fileFolder1,
     'fileFolder2' : fileFolder2,
     };
  }

  Future<Config> fromFile() async {
     String configPath = r'config\config.json.txt';
    if (Platform.isLinux) {
      configPath = r'config/configLinux.json.txt';
    }
    if (Platform.isWindows) {
      configPath = r'config\configWindows.json.txt';
    }
    final file = File(configPath);
    final jsonString = await file.readAsString();
    final jsonMap = json.decode(jsonString);
    return Config.fromJson(jsonMap);
  }

  Future<void> toFile() async {
    String configPath = r'config\config.json.txt';
    if (Platform.isLinux) {
      configPath = r'config/configLinux.json.txt';
    }
    if (Platform.isWindows) {
      configPath = r'config\configWindows.json.txt';
    }
    final file = File(configPath);
     final jsonData = jsonEncode(toJson());
    await file.writeAsString(jsonData);
  }
}
