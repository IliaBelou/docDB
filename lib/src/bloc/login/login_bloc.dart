import 'dart:async';
import 'dart:convert';

import 'package:docdb/src/global.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '/src/models/employee.dart';
import '/src/resources/repository.dart';
import 'package:crypto/crypto.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required Repository dataRepository,
  })  : _dataRepository = dataRepository,
        super(const LoginState()) {
          // Перечисляем ивенты
    on<LoginSubmitted>(_onSubmitted);
    on<LoginOut>(_onLogOut);
    on<LoginUsernameChanged>(_onUsernameChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
  }

  final Repository _dataRepository;

  Future<FutureOr<void>> _onSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
 
        List<Employee> employees = await _dataRepository.getEmployee(state.employee.name!);
        if (employees.isNotEmpty) {
          if (employees.first.passwordHash == state.employee.passwordHash) {
            config.lastLoginName = employees.first.name ?? '';
            config.toFile();
            await _dataRepository.changeFileRepositoryPath(config.fileFolder);
            emit(state.copyWith(status: () => LoginStatus.authenticated));
          } else {
            if (employees.first.passwordHash == (0).toString()) {
              await _dataRepository.setEmployeePasswordHash(state.employee.name!, state.employee.passwordHash!);
              await _dataRepository.changeFileRepositoryPath(config.fileFolder);
              emit(state.copyWith(status: () => LoginStatus.authenticated));
            } else {
              emit(state.copyWith(status: () => LoginStatus.passwordError));
            }
          } 
        } else {
          emit(state.copyWith(status: () => LoginStatus.employeeNotFound));
        }
  }

  FutureOr<void> _onLogOut(LoginOut event, Emitter<LoginState> emit) {
    emit(
      state.copyWith(
        employee: () => state.employee.copyWith(name: '${config.lastLoginName}',passwordHash: '',role: 0),
        status: () => LoginStatus.unauthenticated,
      )
      );
  }

  FutureOr<void> _onUsernameChanged(LoginUsernameChanged event, Emitter<LoginState> emit) {
    
    final username = event.username;
 
    emit(
      state.copyWith(
        //Конструкция вида () => state.employee.copyWith(name: username) - это анонимная функция, которая не принимает никаких аргументов
        // и возвращает значение переменной 'employee'
        // Такая конструкция часто используется в Dart, когда необходимо передать функцию в качестве аргументав другой метод или функцию
        // 
        employee: () => state.employee.copyWith(name: username),
      ),
    );
  }

  FutureOr<void> _onPasswordChanged(LoginPasswordChanged event, Emitter<LoginState> emit) {
        
    final password = event.password;
 
    emit(
      state.copyWith(
        employee: () => state.employee.copyWith(passwordHash:sha256.convert(utf8.encode(password)).toString()),
      ),
    );
  }
}
