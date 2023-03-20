part of 'login_bloc.dart';

enum LoginStatus { unknown, authenticated, unauthenticated, isSubmissionInProgress, passwordError , employeeNotFound }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.unknown,
    this.employee = const Employee(name:'unknown',role: 0,passwordHash: 'unknown'),
  });

  // Какие параметры хранит состояние
  final LoginStatus status;
  final Employee employee;


  LoginState copyWith({
    LoginStatus Function()? status,
    Employee Function()? employee,
  }) {
    return LoginState(
      status: status != null ? status() : this.status,
      employee: employee != null ? employee() : this.employee,
    );
  }

  @override
  List<Object?> get props => [
        status,employee
      ];
}