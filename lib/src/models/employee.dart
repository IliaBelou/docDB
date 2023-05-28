import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  final String? name;
  final int? role;
  final String? passwordHash;

  const Employee(
      {required this.name, required this.role, required this.passwordHash});

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
        name: map['Employee_name'],
        role: map['role'],
        passwordHash: map['PasswordHash']);
  }

  Employee copyWith({String? name, int? role, String? passwordHash}) =>
      Employee(
        name: name ?? this.name,
        role: role ?? this.role,
        passwordHash: passwordHash ?? this.passwordHash,
      );

  @override
  List<Object?> get props => [name, role, passwordHash];
}
