import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../documentsPage/document_edit_form.dart';
import '/src/resources/repository.dart';
import 'package:cross_file/cross_file.dart';
import '/src/bloc/events/bloc/event_table_bloc.dart';
import '/src/view/eventsPage/event_table.dart';
import '../../widgets/desktop_drag_document_widget.dart';


//Разделение на Page и View является хорошей практикой при построении приложений, основанных на паттерне Bloc во Flutter.
// Page отвечает за создание блока и обработку событий в блоке. Он также может содержать другие блоки, виджеты и элементы пользовательского интерфейса. 
// В основном, Page занимается общим управлением состоянием приложения и передачей необходимой информации в View.
class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EventTableBloc(
        dataRepository: context.read<Repository>(),
      ),
      child: const EventView(),
    );
  }
}

class EventView extends StatelessWidget {
  const EventView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

        void documentDialogClosed() {
      print("DocumentDialogClosed");
    }

    void showAddDocumentDialog(List<XFile> files) {
      debugPrint("showAddDocumentDialog");
      showDialog(
        context: context,
        builder: (BuildContext context) {
            return DocumentAddDialog(files,documentDialogClosed);
      },
    );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('События'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blueGrey,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
      ),
      body: Center(
        child: Column(
          children: [
                Expanded(child: EventTable(openDocumentEdit: showAddDocumentDialog)),
                const SizedBox(height: 10,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children:  [
                    SizedBox(height:100,width:100,child: ExampleDragTarget(onDragDoneDialog: showAddDocumentDialog )),
                  ],
                ),
          ],
        )
      ),
    );
  }
}