import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/src/bloc/login/login_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/global.dart';
import '/src/bloc/events/bloc/event_edit_form_bloc.dart';
import '/src/widgets/date_picker_text_field.dart';
import 'package:cross_file/cross_file.dart';
import '../../widgets/desktop_drag_document_widget.dart';

class EventAddDialog extends StatefulWidget {
  const EventAddDialog(
      {super.key,
      required this.parentEventName,
      required this.openDocumentEdit});
  final String parentEventName;
  final Function(List<XFile>) openDocumentEdit;
  @override
  _EventAddDialogState createState() => _EventAddDialogState();
}

class _EventAddDialogState extends State<EventAddDialog> {
  late TextEditingController _eventCreateTimeController;
  late TextEditingController _eventParentController;
  late TextEditingController _infoController;
  late TextEditingController _notationController;
  bool initEventParentController = false;

  String lastEdit = '';

  @override
  void initState() {
    super.initState();
    _eventCreateTimeController = TextEditingController(
        text: DateFormat(config.dateAndTimeFormat).format(DateTime.now()));
    _infoController = TextEditingController(text: '');
    _eventParentController =
        TextEditingController(text: widget.parentEventName);
    _notationController = TextEditingController(text: '');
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
        ..add(EventEditFormInit(
            _eventCreateTimeController.text,
            context.read<LoginBloc>().state.employee.name ?? '',
            _eventParentController.text))
        ..add(const EventEditFormAddEventSubscription()),
      child: BlocBuilder<EventEditFormBloc, EventEditFormState>(
        buildWhen: (previous, current) => (current.status != previous.status),
        builder: (context, state) {
          if (state.status == EventEditFormStatus.initial) {
            return AddEventForm(
                _eventCreateTimeController,
                _infoController,
                _eventParentController,
                _notationController,
                initEventParentController,
                widget.openDocumentEdit);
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
  AddEventForm(
      this._eventCreateTimeController,
      this._infoController,
      this.eventParentController,
      this._notationController,
      initEventParentController,
      this.openDocumentEdit,
      {super.key});

  final TextEditingController _eventCreateTimeController;
  final TextEditingController eventParentController;
  final TextEditingController _infoController;
  final TextEditingController _notationController;
  final Function(List<XFile>) openDocumentEdit;
  bool initEventParentController = false;
  bool initAttachedDocument = false;

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    //callback functions
    void onDatePicked(DateTime dateAndTime) {
      context.read<EventEditFormBloc>().add(EventEditFormEventCreateDateChanged(
          DateFormat(config.dateAndTimeFormat).format(dateAndTime)));
    }

    return BlocBuilder<EventEditFormBloc, EventEditFormState>(
      builder: (context, state) {
        debugPrint("AddEventFormRebuild");
        return AlertDialog(
          title: const Text('Добавить событие'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              //Содержание
              Container(
                constraints:
                    const BoxConstraints(maxHeight: 100, maxWidth: 300),
                child: SingleChildScrollView(
                  child: TextField(
                    maxLength: 50,
                    maxLines: 1,
                    controller: _infoController,
                    decoration: const InputDecoration(
                      labelText: 'Название',
                      icon: Icon(Icons.file_open),
                    ),
                    onChanged: (info) => context
                        .read<EventEditFormBloc>()
                        .add(EventEditFormInfoChanged(info)),
                  ),
                ),
              ),
              DatePickerTextField(
                onDatePicked: onDatePicked,
                descriptionText: "Дата регистрации",
              ),
              //Тип события
              Row(
                children: [
                  const Icon(
                    Icons.event_note,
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
                    child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("Тип события"),
                        focusNode: FocusNode(canRequestFocus: false),
                        value: state.event.eventType,
                        items:
                            state.eventTypeOptions.map(buildMenuItem).toList(),
                        onChanged: (eventTypeName) => {
                              context.read<EventEditFormBloc>().add(
                                  EventEditFormEventTypeChanged(
                                      eventTypeName ?? ''))
                            }),
                  ),
                ],
              ),

              // Прикрепить документ
              SizedBox(
                width: 300,
                child: Autocomplete<String>(
                  onSelected: (attachedDocumentName) => context
                      .read<EventEditFormBloc>()
                      .add(EventEditFormAttachedDocumentNameChanged(
                          attachedDocumentName,false)),
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    context.read<EventEditFormBloc>().add(
                        EventEditFormAttachedDocumentNameChanged(
                            textEditingValue.text,false));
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
                    if (state.attachedNameFromExternal == true) {
                      textEditingController.text =
                          state.event.attachedDocumentName!;
                      context.read<EventEditFormBloc>().add(
                        const EventEditFormAttachedDocumentExternalFlag(
                            false));
                    }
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
              ),
              // Прикрепить версию документа
              SizedBox(
                width: 300,
                child: Autocomplete<String>(
                  onSelected: (attachedDocumentVersion) => context
                      .read<EventEditFormBloc>()
                      .add(EventEditFormAttachedDocumentVersionChanged(
                          attachedDocumentVersion,false)),
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    context.read<EventEditFormBloc>().add(
                        EventEditFormAttachedDocumentVersionChanged(
                            textEditingValue.text,false));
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
              ),
              // Предыдущее событиее
              SizedBox(
                width: 300,
                child: Autocomplete<String>(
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
                    if (initEventParentController == false) {
                      textEditingController.text = eventParentController.text;
                      initEventParentController = true;
                    }
                    return TextFormField(
                      //initialValue: eventParentController.text,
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
                      message: "Компания",
                      child: DropdownButton<String>(
                          isExpanded: true,
                          focusNode: FocusNode(canRequestFocus: false),
                          value: state.event.companyName,
                          items: state.companyNameOptions
                              .map(buildMenuItem)
                              .toList(),
                          onChanged: (companyName) => {
                                context.read<EventEditFormBloc>().add(
                                    EventEditFormCompanyChanged(
                                        companyName ?? ''))
                              }),
                    ),
                  ),
                ],
              ),
              //Примечание
              Container(
                constraints:
                    const BoxConstraints(maxHeight: 100, maxWidth: 300),
                child: SingleChildScrollView(
                  child: TextField(
                    maxLines: 1,
                    controller: _notationController,
                    decoration: const InputDecoration(
                      labelText: 'Примечание',
                      icon: Icon(Icons.file_open),
                    ),
                    onChanged: (notation) => context
                        .read<EventEditFormBloc>()
                        .add(EventEditFormNotationChanged(notation)),
                  ),
                ),
              ),
              SizedBox(
                height: 15,
              ),
              SizedBox(
                  height: 100,
                  width: 100,
                  child: ExampleDragTarget(onDragDoneDialog: openDocumentEdit))
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Отмена'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text(state.canCreateEvent ? 'Сохранить' : 'Проверить'),
              onPressed: () {
                // Действия при сохранении данных
                context
                    .read<EventEditFormBloc>()
                    .add(const EventEditFormValidate());
                if (state.canCreateEvent) {
                  context
                      .read<EventEditFormBloc>()
                      .add(const EventEditFormAddEvent());
                  Navigator.of(context).pop();
                }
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
