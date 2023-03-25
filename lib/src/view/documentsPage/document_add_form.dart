import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';

class DocumentAddDialog extends StatefulWidget {
  List<XFile> _files;

  DocumentAddDialog(List<XFile> this._files);

  @override
  _DocumentAddDialogState createState() => _DocumentAddDialogState();
}

class _DocumentAddDialogState extends State<DocumentAddDialog> {
  late TextEditingController _nameController;
  late TextEditingController _fileController;
  late TextEditingController _lastModifiedController;
  late TextEditingController _inheritsFromController;
  late TextEditingController _versionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget._files[0].name);
    _fileController = TextEditingController(text: widget._files[0].path);
    String lastEdit = '';
     widget._files[0].lastModified().then((value) => (
          _lastModifiedController.text = DateFormat('yyyy-MM-dd – kk:mm').format(value)
          ));
     _lastModifiedController = TextEditingController(text: lastEdit);
    _inheritsFromController = TextEditingController(text: 'Наследует от');
    _versionController = TextEditingController(text: 'версия');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fileController.dispose();
    _lastModifiedController.dispose();
    _inheritsFromController.dispose();
    _versionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Документ'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Имя документа'),
            onChanged: (value) => _nameController.text = value,
          ),
          TextField(
            controller: _fileController,
            decoration: const InputDecoration(labelText: 'Ссылка'),
            onChanged: (value) => _fileController.text = value,
          ),
          TextField(
            controller: _lastModifiedController,
            decoration:
                const InputDecoration(labelText: 'Дата последнего изменения'),
            onChanged: (value) => _lastModifiedController.text = value,
          ),
          TextField(
            controller: _inheritsFromController,
            decoration: const InputDecoration(labelText: 'Наследует документ'),
            onChanged: (value) => _inheritsFromController.text = value,
          ),
          TextField(
            controller: _versionController,
            decoration: const InputDecoration(labelText: 'Версия'),
            onChanged: (value) => _versionController.text = value,
          ),
        ],
      ),
      actions: [
        TextButton(
          child: const Text('Отмена'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TextButton(
          child: const Text('Сохранить'),
          onPressed: () {
// Действия при сохранении данных
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
