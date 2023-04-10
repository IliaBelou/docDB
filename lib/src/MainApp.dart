import 'dart:developer';
import 'package:docdb/src/bloc/login/login_bloc.dart';
import 'package:docdb/src/global.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'view/loginPage/loginPage.dart';
import '/src/resources/repository.dart';
import '/src/view/homePage/homePage.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key, required this.dataRepository});

  final Repository dataRepository;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  //Передаем репозиторий для всех виджетов с дереве AppView
  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: widget.dataRepository,
      child: BlocProvider(
        create: (context) => LoginBloc(dataRepository: widget.dataRepository)
          ..add(LoginUsernameChanged(config.lastLoginName ?? '')),
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatefulWidget {
  const AppView({
    super.key,
  });

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  NavigatorState get _navigator => _navigatorKey.currentState!;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      builder: (context, child) {
        return BlocListener<LoginBloc, LoginState>(
          //BlocListener следит за состоянием(см. файл login_state) LoginBloc и если оно изменилось, то осуществляет переход на другую страницу
          //Состояние LoginBloc включает в себя status(статус) и employee(сотрудник), при вводе в поля "сотрудник"  и "пароль" данных
          //состояние LoginBloc меняется, поэтому чтобы у нас не было лишних переходов, ограничиваемся только изменением status
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            switch (state.status) {
              case LoginStatus.authenticated:
                _navigator.pushAndRemoveUntil<void>(
                  MyHomePage.route(),
                  (route) => false,
                );
                break;
              case LoginStatus.unauthenticated:
                _navigator.pushAndRemoveUntil<void>(
                  LoginPage.route(),
                  (route) => false,
                );
                break;
              case LoginStatus.unknown:
                log("$state.status");
                break;
              case LoginStatus.isSubmissionInProgress:
                log("$state.status");
                break;
              case LoginStatus.passwordError:
                log("$state.status");
                break;
              case LoginStatus.employeeNotFound:
                log("$state.status");
                break;
            }
          },
          child: child,
        );
      },
      onGenerateRoute: (_) => SplashPage.route(),
      home: LoginPage(),
      //TODO: добавить theme и стили
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const SplashPage());
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
