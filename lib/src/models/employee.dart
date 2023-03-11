
class Employee {
  String _name;
  String _role;
  String _passwordHash;


  String get name => _name;
  String get accessLvl => _role;
  String get passwordHash => _passwordHash;
 

  Employee(this._name, this._role,this._passwordHash);

   factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee( map['name'], map['AccessLvl'], map['PasswordHash']);
  }


}