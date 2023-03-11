import 'package:flutter/material.dart';
import 'document_table.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _DocumentsPageState createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Документы'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor:Colors.blueGrey,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30)
          )
        ),
      ),
      body: const Center(
        child: DocumentTable(),
      ),
    );
  }
}