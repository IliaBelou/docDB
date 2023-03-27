import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';
import '/src/bloc/documents/document_add_form/bloc/document_add_form_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';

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
    widget._files[0].lastModified().then((value) => (_lastModifiedController
        .text = DateFormat('yyyy-MM-dd – kk:mm').format(value)));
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
    return BlocProvider(
      create: (context) => DocumentAddFormBloc(
        dataRepository: context.read<Repository>(),
      )..add(const DocumentAddFormInit())
      ..add(DocumentAddFormIsDocExistRequested(widget._files[0].name))
      ..add(DocumentAddFormDocNameChanged(widget._files[0].name))
      ..add(DocumentAddFormPathChanged(widget._files[0].path)),
      ..add(DocumentAddForm)
      child: BlocBuilder<DocumentAddFormBloc, DocumentAddFormState>(
        builder: (context, state) {
          if (state.status == DocumentAddFormStatus.documentAdd) {
            return AlertDialog(
            title: const Text('Добавить документ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Имя документа'),
                  onChanged: (docName) =>
                    context.read<DocumentAddFormBloc>().add(DocumentAddFormDocNameChanged(docName)),
                ),
                TextField(
                  controller: _fileController,
                  decoration: const InputDecoration(labelText: 'Ссылка'),
                  onChanged: (docPath) =>
                    context.read<DocumentAddFormBloc>().add(DocumentAddFormPathChanged(docPath)),
                ),
                TextField(
                  controller: _lastModifiedController,
                  readOnly: true,
                  decoration: const InputDecoration(
                      labelText: 'Дата последнего изменения'),
                  onChanged: (docPath) =>
                    context.read<DocumentAddFormBloc>().add(DocumentAddFormPathChanged(docPath)),
                ),
                TextField(
                  controller: _inheritsFromController,
                  decoration:
                      const InputDecoration(labelText: 'Наследует документ'),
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
          }else if (state.status == DocumentAddFormStatus.documentVersionAdd) {
            return const AlertDialog();
          }else if (state.status == DocumentAddFormStatus.sending) {
            return const Center(child: CircularProgressIndicator());
          }else if (state.status == DocumentAddFormStatus.failure) {
            return const Text('error');
          }else {
            return const AlertDialog();
          }
          },
      ),
    );
  }
}
