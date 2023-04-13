import 'package:flutter/material.dart';

class InOutDocPage extends StatefulWidget {
  const InOutDocPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _InOutDocPageState createState() => _InOutDocPageState();
}

class _InOutDocPageState extends State<InOutDocPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Входящие и исходящие документы'),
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
        child: Text('Входящие/Исходящие'),
      ),

    );
  }
}

