import 'package:flutter/material.dart';
import '../../bloc/login/login_bloc.dart';
import '/src/global.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

   static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const LoginPage());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Вход в систему"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            const Logo(),
            EmployeeTextInputField(nameController: TextEditingController(text:config.lastLoginName ),),
            const PasswordTextInputField(),
            const SizedBox(
              height: 25,
            ),
            const ProjectDropDownMenu(),
            const SizedBox(
              height: 25,
            ),
            const LoginButton(),
            const SizedBox(
              height: 130,
            ),
          ],
        ),
      ),
    );
  }
}

// Список выбора проекта
class ProjectDropDownMenu extends StatefulWidget {
  const ProjectDropDownMenu({super.key});

  @override
  _ProjectDropDownMenuState createState() => _ProjectDropDownMenuState();
}

class _ProjectDropDownMenuState extends State<ProjectDropDownMenu> {
  String? value = config.projectName;
  final items = [config.projectName1, config.projectName2];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
      child: DropdownButton<String>(
          focusNode: FocusNode(canRequestFocus: false),
          value: value,
          items: items.map(buildMenuItem).toList(),
          onChanged: (value) => setState(
                () => {
                  this.value = value,
                  if (value == items[0])
                    {
                      config.pathToDb = config.pathToDb1,
                      config.projectName = config.projectName1,
                      config.fileFolder = config.fileFolder1
                    }
                  else
                    {
                      config.pathToDb = config.pathToDb2,
                      config.projectName = config.projectName2,
                      config.fileFolder = config.fileFolder2
                    }
                },
              )),
    );
  }

  DropdownMenuItem<String> buildMenuItem(String item) => DropdownMenuItem(
        value: item,
        child: Text(
          item,
          style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 15),
        ),
      );
}

//Кнопка логин
class LoginButton extends StatelessWidget {
  const LoginButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 250,
      decoration: BoxDecoration(
          color: Colors.blue, borderRadius: BorderRadius.circular(20)),
      child: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        child: TextButton(
          onPressed: () {
          context.read<LoginBloc>().add(const LoginSubmitted());
          },
          child: const Text(
            'Войти в систему',
            style: TextStyle(color: Colors.white, fontSize: 25),
          ),
        ),
      ),
    );
  }
}

// Окно ввода пароля
class PasswordTextInputField extends StatelessWidget {
  const PasswordTextInputField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        return SizedBox(
          height: 50,
          width: 250,
          child: Padding(
            padding:
                const EdgeInsets.only(left: 15.0, right: 15.0, top: 15, bottom: 0),
            child: TextField(
              obscureText: true,
              onChanged: (password) =>
                  context.read<LoginBloc>().add(LoginPasswordChanged(password)),
              decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: (state.status == LoginStatus.passwordError) ? 'Неверный пароль' : 'Пароль' ,
                  hintText: 'Введите пароль',
                  // errorText: (state.status == LoginStatus.passwordError) ? 'неверный пароль' : null,
                  ),
              onSubmitted: (str) => context.read<LoginBloc>().add(const LoginSubmitted()) ,
            ),
          ),
        );
      },
    );
  }
}

//Окно ввода пользователя
class EmployeeTextInputField extends StatelessWidget {
  EmployeeTextInputField({
    super.key,
    required this.nameController
  });
  TextEditingController nameController;

  void initState() {
    nameController.text = config.lastLoginName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        return SizedBox(
          height: 50,
          width: 250,
          child: Padding(
            padding:
            const EdgeInsets.only(left: 15.0, right: 15.0, top: 15, bottom: 0),
            child: TextField(
              controller: nameController,
              obscureText: false,
              onChanged: (username) =>
                  context.read<LoginBloc>().add(LoginUsernameChanged(username)),
              decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: (state.status == LoginStatus.employeeNotFound) ? 'Сотрудник не найден' : 'Сотрудник' ,
                  hintText: 'Сидоров И.Н.'),
            ),
          ),
        );
      },
    );
  }
}

//Лого
class Logo extends StatelessWidget {
  const Logo({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 60.0),
      child: Center(
        child: SizedBox(
            width: 200,
            height: 150,
            child: Image.asset('assets/images/flutter-logo.png')),
      ),
    );
  }
}
