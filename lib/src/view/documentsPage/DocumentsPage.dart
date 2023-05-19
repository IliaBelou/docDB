import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'document_table.dart';
import '/src/bloc/documents/bloc/document_table_bloc.dart';
import '/src/resources/repository.dart';
import '../../widgets/desktop_drag_document_widget.dart';
import 'package:cross_file/cross_file.dart';
import 'document_edit_form.dart';

//Разделение на Page и View является хорошей практикой при построении приложений, основанных на паттерне Bloc во Flutter.
// Page отвечает за создание блока и обработку событий в блоке. Он также может содержать другие блоки, виджеты и элементы пользовательского интерфейса. 
// В основном, Page занимается общим управлением состоянием приложения и передачей необходимой информации в View.
class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentTableBloc(
        dataRepository: context.read<Repository>(),
      ),
      child: const DocumentView(),
    );
  }
}

// View отвечает за отображение пользовательского интерфейса и реагирует на изменения состояния. 
// Он не знает о блоке или логике приложения, а только отображает полученные данные.
class DocumentView extends StatelessWidget {
  const DocumentView({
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
        title: const Text('Документы'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blueGrey,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
      ),
      body: Center(
        child: Column(
          children: [
                Expanded(child: DocumentTable(openDocumentEdit: showAddDocumentDialog)),
                const SizedBox(height: 10,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(height:100,width:100,child: ExampleDragTarget(onDragDoneDialog: showAddDocumentDialog )),
                  ],
                ),
          ],
        )
      ),
    );
  }
}
