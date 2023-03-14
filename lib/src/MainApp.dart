import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:docdb/src/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'view/loginPage/loginPage.dart';
import '/src/resources/repository.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.dataRepository});

  final Repository dataRepository;

  //Передаем репозиторий для всех виджетов с дереве AppView
  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: dataRepository,
      child: const AppView(),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      //TODO: добавить theme и стили
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}
