import 'package:rxdart/rxdart.dart';
import '/src/models/employee.dart';
import '/src/resources/repository.dart';

class EmployeeBloc {
  final _repository = Repository();
  final _employeeFetcher = PublishSubject<List<Employee>>();
  
  //3.Через поток и StreamBuilder<List<Employee>> обновляется UI 
  Stream<List<Employee>> get allEmployees => _employeeFetcher.stream;
  //Events
  //1.UI вызывает метод fetchAllEmployees для получения данных.
  //Запрос таблицы пользователей
  fetchAllEmployees() async {
    List<Employee> employeesModel = await _repository.getDataFromDbEmployee();
    //2.В поток добавляются данные, если запрос успешен.
    _employeeFetcher.sink.add(employeesModel);
  }
  //Запрос 
  dispose() {
    _employeeFetcher.close();
  }
}

final bloc = EmployeeBloc();