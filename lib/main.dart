// ignore_for_file: library_private_types_in_public_api
import 'package:flutter/material.dart';
import '/src/MainApp.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';

void main() {
  //TODO: вынести репозиторий в отдельный package
  //Репозиторий
  final dataRepository = Repository();
  runApp(MainApp(dataRepository: dataRepository,));
  //loggingSubscription.cancel();
}

