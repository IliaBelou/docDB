// ignore_for_file: library_private_types_in_public_api
import 'package:flutter/material.dart';
import '/src/MainApp.dart';
import '/src/resources/repository.dart';
import '/src/global.dart';

void main() async {
  //TODO: вынести репозиторий в отдельный package
  //Репозиторий
  config = await Config.fromFile();
  final dataRepository = Repository();
  runApp(MainApp(dataRepository: dataRepository,));
}

