
import 'package:flutter/material.dart';
import '/src/MainApp.dart';
import '/src/resources/repository.dart';
import '/src/global.dart';

void main() async {
  //TODO: вынести репозиторий в отдельный package
  //Репозиторий
  config = await config.fromFile();
  final dataRepository = Repository();
  runApp(MainApp(dataRepository: dataRepository,));
}

