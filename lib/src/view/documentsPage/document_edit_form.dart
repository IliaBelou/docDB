import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';
import '/src/bloc/documents/document_edit_form/bloc/document_edit_form_bloc.dart';
import '/src/bloc/login/login_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/global.dart';
import '/src/widgets/date_picker_text_field.dart';

class DocumentAddDialog extends StatefulWidget {
  List<XFile> _files;
  final Function() dialogClosed;

  DocumentAddDialog(List<XFile> this._files, this.dialogClosed);

  @override
  _DocumentAddDialogState createState() => _DocumentAddDialogState();
}

class _DocumentAddDialogState extends State<DocumentAddDialog> {
  late TextEditingController _nameController;
  late TextEditingController _fileController;
  late TextEditingController _inheritsFromController;
  late TextEditingController _versionController;
  late TextEditingController _docCreateTimeController;
  String lastEdit = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget._files[0].name);
    _fileController = TextEditingController(text: widget._files[0].path);
    widget._files[0].lastModified().then((value) =>
        (lastEdit = DateFormat(config.dateAndTimeFormat).format(value)));
    _inheritsFromController = TextEditingController(text: 'Наследует от');
    _versionController = TextEditingController(text: 'версия');
    _docCreateTimeController = TextEditingController(
        text: DateFormat(config.dateAndTimeFormat).format(DateTime.now()));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fileController.dispose();
    _inheritsFromController.dispose();
    _versionController.dispose();
    widget.dialogClosed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentEditFormBloc(
        dataRepository: context.read<Repository>(),
      )
        ..add(DocumentEditFormInit(
            docCreateDate: _docCreateTimeController.text,
            docExpectedCompletionDate:
                DateFormat(config.dateAndTimeFormat).format(DateTime.now()),
            docName: widget._files[0].name,
            docOwner: (context.read<LoginBloc>().state.employee.name ?? ''),
            docVersionCreateDate: lastEdit,
            docVersionCreatorEmployee:
                (context.read<LoginBloc>().state.employee.name ?? ''),
            docVersionDocName: widget._files[0].name,
            docVersionPath: widget._files[0].path)),
      child: BlocBuilder<DocumentEditFormBloc, DocumentEditFormState>(
        builder: (context, state) {
          if (state.status == DocumentEditFormStatus.documentAdd) {
            return AddDocumentForm(
                nameController: _nameController,
                lastModifiedController: _docCreateTimeController,
                inheritsFromController: _inheritsFromController);
          } else if (state.status ==
              DocumentEditFormStatus.documentVersionAdd) {
            context
                .read<DocumentEditFormBloc>()
                .add(DocumentEditFormDocVersionCreateDateChanged(lastEdit));
            return AddDocumentVersionForm(
                path: widget._files[0].path, lastModified: lastEdit,latestVersion: state.docVersion.version ?? "",);
          } else if (state.status == DocumentEditFormStatus.sending ) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.status == DocumentEditFormStatus.failure) {
            return const Text('error');
          } else {
            return const AlertDialog();
          }
        },
      ),
    );
  }
}

class AddDocumentForm extends StatelessWidget {
  AddDocumentForm({
    super.key,
    required TextEditingController nameController,
    required TextEditingController lastModifiedController,
    required TextEditingController inheritsFromController,
  })  : _nameController = nameController,
        _lastModifiedController = lastModifiedController,
        _inheritsFromController = inheritsFromController;

  final TextEditingController _nameController;
  final TextEditingController _lastModifiedController;
  final TextEditingController _inheritsFromController;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    //callback functions
    void onDatePicked(DateTime dateAndTime) {
      context.read<DocumentEditFormBloc>().add(
          DocumentEditFormDocExpectedCompletionDateChanged(
              DateFormat(config.dateAndTimeFormat).format(dateAndTime)));
    }

    return BlocBuilder<DocumentEditFormBloc, DocumentEditFormState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Добавить документ'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Имя документа',
                  icon: Icon(Icons.file_open),
                ),
                onChanged: (docName) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocNameChanged(docName)),
              ),
              TextField(
                readOnly: true,
                controller: _lastModifiedController,
                decoration: const InputDecoration(
                  labelText: 'Дата регистрации',
                  icon: Icon(Icons.calendar_today),
                ),
                onChanged: (docCreateDate) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocCreateDateChanged(docCreateDate)),
              ),
              DatePickerTextField(onDatePicked: onDatePicked,descriptionText: "Завершить документ"),
              Autocomplete<String>(
                onSelected: (docParentName) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocParentNameChanged(docParentName)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context.read<DocumentEditFormBloc>().add(
                      DocumentEditFormDocParentNameChanged(
                          textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.docParentNameOptions;
                },
                optionsViewBuilder: (BuildContext context,
                    AutocompleteOnSelected<String> onSelected,
                    Iterable<String> options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4.0,
                      child: SizedBox(
                        height: 200.0,
                        width: 300.0,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: ListTile.divideTiles(
                            context: context,
                            tiles: state.docParentNameOptions
                                .map((option) => ListTile(
                                      title: Text(option),
                                      onTap: () {
                                        onSelected(option);
                                      },
                                    )),
                          ).toList(),
                        ),
                      ),
                    ),
                  );
                },
                fieldViewBuilder: (BuildContext context,
                    TextEditingController textEditingController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted) {
                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    onFieldSubmitted: (_) => onFieldSubmitted(),
                    decoration: const InputDecoration(
                      labelText: 'Наследует документ',
                      icon: Icon(Icons.file_open),
                    ),
                  );
                },
              ),
              //Компания
              Row(
                children: [
                  const Icon(
                    Icons.file_open,
                    size: 24,
                    color: Colors.black45,
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Container(
                    width: 270,
                    height: 50,
                    decoration:
                        BoxDecoration(borderRadius: BorderRadius.circular(5)),
                    child: Tooltip(
                      message: "Организация",
                      child: DropdownButton<String>(
                          isExpanded: true,
                          focusNode: FocusNode(canRequestFocus: false),
                          value: state.document.companyName,
                          items: state.companyNameOptions
                              .map(buildMenuItem)
                              .toList(),
                          onChanged: (companyName) => {
                                context.read<DocumentEditFormBloc>().add(
                                    DocumentEditFormCompanyChanged(
                                        companyName ?? ''))
                              }),
                    ),
                  ),
                ],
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
                context
                    .read<DocumentEditFormBloc>()
                    .add(const DocumentEditFormAddDoc());
                // Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

class AddDocumentVersionForm extends StatelessWidget {
  AddDocumentVersionForm({
    super.key,
    required String path,
    required String lastModified,
    required String latestVersion,
  })  : _path = path,
        _lastModifiedController = TextEditingController(text: lastModified),
        _versionController = TextEditingController(text: latestVersion) ;

  final String _path;
  TextEditingController? _infoController;
  final TextEditingController _lastModifiedController;
  TextEditingController? _inheritsFromController;
  final TextEditingController? _versionController;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DocumentEditFormBloc, DocumentEditFormState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Добавить версию документа'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _lastModifiedController,
                readOnly: true,
                decoration:
                    const InputDecoration(labelText: 'Версия документа от'),
                onChanged: (docCreateDate) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocVersionCreateDateChanged(
                        docCreateDate)),
              ),
              Autocomplete<String>(
                onSelected: (docVersionParentName) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocVersionParentChanged(
                        docVersionParentName)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context.read<DocumentEditFormBloc>().add(
                      DocumentEditFormDocVersionParentChanged(
                          textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.docVersionParentOptions;
                },
                optionsViewBuilder: (BuildContext context,
                    AutocompleteOnSelected<String> onSelected,
                    Iterable<String> options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4.0,
                      child: SizedBox(
                        height: 200.0,
                        width: 300.0,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: ListTile.divideTiles(
                            context: context,
                            tiles: state.docVersionParentOptions
                                .map((option) => ListTile(
                                      title: Text(option),
                                      onTap: () {
                                        onSelected(option);
                                      },
                                    )),
                          ).toList(),
                        ),
                      ),
                    ),
                  );
                },
                fieldViewBuilder: (BuildContext context,
                    TextEditingController textEditingController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted) {
                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    onFieldSubmitted: (_) => onFieldSubmitted(),
                    decoration: const InputDecoration(
                        labelText: 'Наследует версию документ'),
                  );
                },
              ),
              TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите версию';
                  }
                  return null;
                },
                controller: _versionController,
                decoration: const InputDecoration(
                    labelText: 'Версия', hintText: '0.0.0'),
                onChanged: (docVersion) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocVersionVersionChanged(docVersion)),
              ),
              TextField(
                controller: _infoController,
                decoration: const InputDecoration(labelText: 'Примечание'),
                onChanged: (docVersioninfo) => context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormDocVersionInfoChanged(docVersioninfo)),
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
                context
                    .read<DocumentEditFormBloc>()
                    .add(DocumentEditFormAddDocVersion(_path));
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}

DropdownMenuItem<String> buildMenuItem(String item) => DropdownMenuItem(
      value: item,
      child: Text(
        item,
        style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 15),
      ),
    );
