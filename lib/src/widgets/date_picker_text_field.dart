import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/src/global.dart';

class DatePickerTextField extends StatefulWidget {
  const DatePickerTextField({Key? key,required this.onDatePicked,required this.descriptionText}) : super(key: key);

  final Function(DateTime) onDatePicked;
  final String descriptionText;

  @override
  _DatePickerTextFieldState createState() => _DatePickerTextFieldState();
}

class _DatePickerTextFieldState extends State<DatePickerTextField> {
  final TextEditingController _textEditingController = TextEditingController();
  DateTime? _selectedDate;

  void initState() {
    _textEditingController.text = DateFormat(config.dateAndTimeFormat).format(DateTime.now());
  }


  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _textEditingController,
      readOnly: true,
      decoration: InputDecoration(
        icon: const Icon(Icons.calendar_today),
        labelText: widget.descriptionText,
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          cancelText: 'Отмена',
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null && picked != _selectedDate) {
          setState(() {
            _selectedDate = picked;
            _textEditingController.text = DateFormat.yMd().format(picked);
            widget.onDatePicked(picked);
          });
        }
      },
    );
  }
}