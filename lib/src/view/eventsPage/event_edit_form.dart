import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/src/bloc/login/login_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/global.dart';
import '/src/bloc/events/bloc/event_edit_form_bloc.dart';

class EventAddDialog extends StatefulWidget {
  const EventAddDialog({super.key});

  @override
  _EventAddDialogState createState() => _EventAddDialogState();
}

class _EventAddDialogState extends State<EventAddDialog> {
  late TextEditingController _eventCreateTimeController;

  late TextEditingController _infoController;

  String lastEdit = '';

  @override
  void initState() {
    super.initState();
    _eventCreateTimeController = TextEditingController(
        text: DateFormat(config.dateAndTimeFormat).format(DateTime.now()));
    _infoController = TextEditingController(
        text: '');
  }

  @override
  void dispose() {
    _eventCreateTimeController.dispose();
    _infoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EventEditFormBloc(
        dataRepository: context.read<Repository>(),
      )
        ..add(const EventEditFormInit())
        ..add(EventEditFormEventCreateDateChanged(
            _eventCreateTimeController.text))
        ..add(EventEditFormCreatorEmployeeChanged(
            (context.read<LoginBloc>().state.employee.name ?? ''))),
      child: BlocBuilder<EventEditFormBloc, EventEditFormState>(
        builder: (context, state) {
          if (state.status == EventEditFormStatus.initial) {
            return AddEventForm(_eventCreateTimeController, _infoController);
          } else if (state.status == EventEditFormStatus.sending) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.status == EventEditFormStatus.failure) {
            return const Text('error');
          } else {
            return const AlertDialog();
          }
        },
      ),
    );
  }
}

class AddEventForm extends StatelessWidget {
  AddEventForm(this._eventCreateTimeController, this._infoController,
      {super.key});

  final TextEditingController _eventCreateTimeController;

  final TextEditingController _infoController;

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventEditFormBloc, EventEditFormState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Добавить событие'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //Содержание
              TextField(
                controller: _infoController,
                decoration: const InputDecoration(
                  labelText: 'Содержание',
                  icon: Icon(Icons.file_open),
                ),
                onChanged: (info) => context
                    .read<EventEditFormBloc>()
                    .add(EventEditFormInfoChanged(info)),
              ),
              // Дата регистрации события
              TextField(
                controller: _eventCreateTimeController,
                decoration: const InputDecoration(
                  labelText: 'Дата регистрации',
                  icon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
              ),
              // Тип события
              Autocomplete<String>(
                onSelected: (eventTypeName) => context
                    .read<EventEditFormBloc>()
                    .add(EventEditFormEventTypeChanged(eventTypeName)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context.read<EventEditFormBloc>().add(
                      EventEditFormEventTypeChanged(textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.eventTypeOptions;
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
                            tiles:
                                state.eventTypeOptions.map((option) => ListTile(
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
                      labelText: 'Тип события',
                      icon: Icon(Icons.file_open),
                    ),
                  );
                },
              ),
              // Прикрепить документ
              Autocomplete<String>(
                onSelected: (attachedDocumentName) => context
                    .read<EventEditFormBloc>()
                    .add(EventEditFormAttachedDocumentNameChanged(
                        attachedDocumentName)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context.read<EventEditFormBloc>().add(
                      EventEditFormAttachedDocumentNameChanged(
                          textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.attachedDocumentNameOptions;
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
                            tiles: state.attachedDocumentNameOptions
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
                      labelText: 'Прикрепить документ',
                      icon: Icon(Icons.file_open),
                    ),
                  );
                },
              ),
              // Прикрепить версию документа
              Autocomplete<String>(
                onSelected: (attachedDocumentVersion) => context
                    .read<EventEditFormBloc>()
                    .add(EventEditFormAttachedDocumentVersionChanged(
                        attachedDocumentVersion)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context.read<EventEditFormBloc>().add(
                      EventEditFormAttachedDocumentVersionChanged(
                          textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.attachedDocumentVersionOptions;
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
                            tiles: state.attachedDocumentVersionOptions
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
                      labelText: 'Версия документа',
                      icon: Icon(Icons.file_open),
                    ),
                  );
                },
              ),
              // Предыдущее событиее
              Autocomplete<String>(
                onSelected: (prevEvent) => context
                    .read<EventEditFormBloc>()
                    .add(EventEditFormPrevEventIdChanged(prevEvent)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context.read<EventEditFormBloc>().add(
                      EventEditFormPrevEventIdChanged(textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.prevEventIdOptions;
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
                            tiles: state.prevEventIdOptions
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
                      labelText: 'Наследует событие',
                      icon: Icon(Icons.file_open),
                    ),
                  );
                },
              ),
              // Компания
              Autocomplete<String>(
                onSelected: (company) => context
                    .read<EventEditFormBloc>()
                    .add(EventEditFormCompanyChanged(company)),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  context
                      .read<EventEditFormBloc>()
                      .add(EventEditFormCompanyChanged(textEditingValue.text));
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return state.companyNameOptions;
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
                            tiles: state.companyNameOptions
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
                      labelText: 'Компания',
                      icon: Icon(Icons.file_open),
                    ),
                  );
                },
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
                    .read<EventEditFormBloc>()
                    .add(const EventEditFormAddEvent());
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
