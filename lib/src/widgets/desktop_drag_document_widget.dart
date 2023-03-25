import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:cross_file/cross_file.dart';



class ExampleDragTarget extends StatefulWidget {
  const ExampleDragTarget({Key? key}) : super(key: key);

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
      onDragDone: (detail) async {
        setState(() {
          _list.addAll(detail.files);
        });

        debugPrint('onDragDone:');
        for (final file in detail.files) {
          debugPrint('  ${file.path} ${file.name}'
              '  ${await file.lastModified()}'
              '  ${await file.length()}'
              '  ${file.mimeType}');
        }
      },
      onDragUpdated: (details) {
        setState(() {
          offset = details.localPosition;
        });
      },
      onDragEntered: (detail) {
        setState(() {
          _dragging = true;
          offset = detail.localPosition;
        });
      },
      onDragExited: (detail) {
        setState(() {
          _dragging = false;
          offset = null;
        });
      },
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
          child: Stack(
            children: [
              if (_list.isEmpty)
                Center(
                  child: Column(mainAxisAlignment:MainAxisAlignment.center ,children: const [
                    Text('Добавить документ',textAlign: TextAlign.center,style: TextStyle(color: Colors.black45),),
                    SizedBox(height: 10,),
                    Icon(Icons.add_box_rounded)
                  ],),
                  )
              else
                Text(_list.map((e) => e.path).join("\n")),
              if (offset != null)
                Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    '$offset',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }
}
