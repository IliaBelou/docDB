import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';
import '/src/bloc/documents/document_edit_form/bloc/document_edit_form_bloc.dart';
import '/src/bloc/login/login_bloc.dart';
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
      create: (context) => DocumentEditFormBloc(
        dataRepository: context.read<Repository>(),
      )..add(const DocumentEditFormInit())
      ..add(DocumentEditFormIsDocExist(widget._files[0].name))
      ..add(DocumentEditFormDocNameChanged(widget._files[0].name))
      ..add(DocumentEditFormDocVersionPathChanged(widget._files[0].path))
      ..add(DocumentEditFormDocCreateDateChanged(_lastModifiedController.text))
      ..add(DocumentEditFormDocOwnerChanged((context.read<LoginBloc>().state.employee.name ?? ''))),
      child: BlocBuilder<DocumentEditFormBloc, DocumentEditFormState>(
        builder: (context, state) {
          if (state.status == DocumentEditFormStatus.documentAdd) {
            return AlertDialog(
            title: const Text('Добавить документ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Имя документа'),
                  onChanged: (docName) =>
                    context.read<DocumentEditFormBloc>().add(DocumentEditFormDocNameChanged(docName)),
                ),
                TextField(
                  controller: _lastModifiedController,
                  readOnly: true,
                  decoration: const InputDecoration(
                      labelText: 'Дата последнего изменения'),
                  onChanged: (docCreateDate) =>
                    context.read<DocumentEditFormBloc>().add(DocumentEditFormDocCreateDateChanged(docCreateDate)),
                ),
                TextField(
                  controller: _inheritsFromController,
                  decoration:
                      const InputDecoration(labelText: 'Наследует документ'),
                  onChanged: (docParentName) =>
                    context.read<DocumentEditFormBloc>().add(DocumentEditFormDocParentNameChanged(docParentName)),
                ),
                TextField(
                  controller: _versionController,
                  decoration: const InputDecoration(labelText: 'Версия'),
                  onChanged: (docVersion) =>
                    context.read<DocumentEditFormBloc>().add(DocumentEditFormDocVersionChanged(docVersion)),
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
                  context.read<DocumentEditFormBloc>().add(const DocumentEditFormAddDoc());
                  // Navigator.of(context).pop();
                },
              ),
            ],
          );
          }else if (state.status == DocumentEditFormStatus.documentVersionAdd) {
            return const AlertDialog(title: Text('Добавить версию' ));
          }else if (state.status == DocumentEditFormStatus.sending) {
            return const Center(child: CircularProgressIndicator());
          }else if (state.status == DocumentEditFormStatus.failure) {
            return const Text('error');
          }else {
            return const AlertDialog();
          }
          },
      ),
    );
  }
}
