import 'package:equatable/equatable.dart';

class Company extends Equatable {

  final int? companyId;
  final String? companyName;

  const Company(
      {required this.companyId, required this.companyName});

  factory Company.fromMap(Map<String, dynamic> map) {
    return Company(
        companyId: map['company_id'],
        companyName: map['company_name'],
        );
  }

  Company copyWith({int? companyId, String? companyName}) =>
      Company(
        companyId: companyId ?? this.companyId,
        companyName: companyName ?? this.companyName,
      );

  @override
  List<Object?> get props => [companyId, companyName];
}