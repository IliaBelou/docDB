
import 'package:flutter/material.dart';
import '/src/global.dart';
import '/src/presentation/homePage/homePage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Вход в систему"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: const <Widget>[
            Logo(),
            EmployeeTextInputField(),
            PasswordTextInputField(),
            SizedBox(
              height: 25,
            ),
            ProjectDropDownMenu(),
            SizedBox(
              height: 25,
            ),
            LoginButton(),
            SizedBox(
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
  String? value = "ИСБУ-23900";
  final items = ["ИСБУ-23900", "ИСБУ-НК"];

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
                  if (value == "ИСБУ-23900")
                    {
                      pathToDb =
                          r'C:\VS projects\Flutter\DBs\SQlite\docDB\doc_dbDatabase.db'
                    }
                  else
                    {
                      pathToDb =
                          r'C:\VS projects\Flutter\DBs\SQlite\docDB\doc_dbDatabase.db'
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
      child: TextButton(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => MyHomePage(
                        title: 'title',
                      )));
        },
        child: const Text(
          'Войти в систему',
          style: TextStyle(color: Colors.white, fontSize: 25),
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
    return const SizedBox(
      height: 50,
      width: 250,
      child: Padding(
        padding: EdgeInsets.only(left: 15.0, right: 15.0, top: 15, bottom: 0),
        //padding: EdgeInsets.symmetric(horizontal: 15),
        child: TextField(
          obscureText: true,
          decoration: InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Пароль',
              hintText: 'Введите пароль'),
        ),
      ),
    );
  }
}

//Окно ввода пользователя
class EmployeeTextInputField extends StatelessWidget {
  const EmployeeTextInputField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 50,
      width: 250,
      child: Padding(
        padding: EdgeInsets.only(left: 15.0, right: 15.0, top: 15, bottom: 0),
        //padding: EdgeInsets.symmetric(horizontal: 15),
        child: TextField(
          obscureText: true,
          decoration: InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Сотрудник',
              hintText: 'Сидоров И.Н.'),
        ),
      ),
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