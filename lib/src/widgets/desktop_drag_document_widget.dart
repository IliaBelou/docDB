import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:cross_file/cross_file.dart';



class ExampleDragTarget extends StatefulWidget {
  const ExampleDragTarget({Key? key, required this.onDragDoneDialog}) : super(key: key);

  final Function(List<XFile>) onDragDoneDialog;

  @override
  _ExampleDragTargetState createState() => _ExampleDragTargetState();
}

class _ExampleDragTargetState extends State<ExampleDragTarget> {
  final List<XFile> _list = [];

  bool _dragging = false;

  Offset? offset;

  @override
  Widget build(BuildContext context) {
    return DropTarget(
      //Обработчики callback-функций
      onDragDone: onDragDoneHandler,
      onDragUpdated: onDragUpdatedHandler,
      onDragEntered: onDragEnteredHandler,
      onDragExited: onDragExitedHandler,
      child: DottedBorder(
          color: Colors.black,
          radius: const Radius.elliptical(30, 30),
          strokeWidth: 1,
          dashPattern: const [
            3,
            3,
          ],
        child: Container(
          height: 100,
          width: 100,
          color: _dragging ? Colors.blue.withOpacity(0.4) : Colors.white,
          child: Center(
            child: Column(mainAxisAlignment:MainAxisAlignment.center ,children: const [
              Text('Добавить документ',textAlign: TextAlign.center,style: TextStyle(color: Colors.black45),),
              SizedBox(height: 10,),
              Icon(Icons.add_box_rounded,color:Colors.black45,)
            ],),
            ),
        ),
      ),
    );
  }

  void onDragExitedHandler(detail) {
      setState(() {
        _dragging = false;
        // offset = null;
      });
    }

  void onDragEnteredHandler(detail) {
      setState(() {
        _dragging = true;
        // offset = detail.localPosition;
      });
    }

  void onDragUpdatedHandler(details) {
      setState(() {
        // offset = details.localPosition;
      });
    }

  void onDragDoneHandler(detail) async {
      setState(() {
        _list.clear();
        _list.addAll(detail.files);
      });
  
      debugPrint('onDragDone:');
      for (final file in detail.files) {
        debugPrint('  ${file.path} ${file.name}'
            '  ${await file.lastModified()}'
            '  ${await file.length()}'
            '  ${file.mimeType}');
      }
      widget.onDragDoneDialog(_list);
    }
}
