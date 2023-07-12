import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import '/src/models/event.dart';
import 'dart:math';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:cross_file/cross_file.dart';
import '/src/view/documentsPage/document_version_list.dart';

class IndexPair {
  const IndexPair(this.parent, this.child);
  final int parent;
  final int child;
}

class TreeViewPage extends StatefulWidget {
  const TreeViewPage({Key? key, required this.events,required this.openDocumentEdit}) : super(key: key);
  final Function(List<XFile>) openDocumentEdit;
  final List<Event> events;
  @override
  _TreeViewPageState createState() => _TreeViewPageState();
}

class _TreeViewPageState extends State<TreeViewPage> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: 700,
        height: 700,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Wrap(
              children: [
                Container(
                  width: 100,
                  child: TextFormField(
                    initialValue: builder.siblingSeparation.toString(),
                    decoration:
                        InputDecoration(labelText: "Расстояние между нодами"),
                    onChanged: (text) {
                      builder.siblingSeparation = int.tryParse(text) ?? 100;
                      this.setState(() {});
                    },
                  ),
                ),
                Container(
                  width: 100,
                  child: TextFormField(
                    initialValue: builder.levelSeparation.toString(),
                    decoration:
                        InputDecoration(labelText: "Расстоние между уровнями"),
                    onChanged: (text) {
                      builder.levelSeparation = int.tryParse(text) ?? 100;
                      this.setState(() {});
                    },
                  ),
                ),
                Container(
                  width: 100,
                  child: TextFormField(
                    initialValue: builder.subtreeSeparation.toString(),
                    decoration:
                        InputDecoration(labelText: "Расстояние между ветками"),
                    onChanged: (text) {
                      builder.subtreeSeparation = int.tryParse(text) ?? 100;
                      this.setState(() {});
                    },
                  ),
                ),
                Container(
                  width: 100,
                  child: TextFormField(
                    initialValue: builder.orientation.toString(),
                    decoration: InputDecoration(labelText: "Ориентация"),
                    onChanged: (text) {
                      builder.orientation = int.tryParse(text) ?? 100;
                      this.setState(() {});
                    },
                  ),
                ),
              ],
            ),
            Expanded(
              child: InteractiveViewer(
                  constrained: false,
                  boundaryMargin: EdgeInsets.all(100),
                  minScale: 0.01,
                  maxScale: 5.6,
                  child: GraphView(
                    graph: graph,
                    algorithm: BuchheimWalkerAlgorithm(
                        builder, TreeEdgeRenderer(builder)),
                    paint: Paint()
                      ..color = Colors.green
                      ..strokeWidth = 1
                      ..style = PaintingStyle.stroke,
                    builder: (Node node) {
                      // I can decide what widget should be shown here based on the id
                      var a = node.key?.value as Event;
                      return rectangleWidget(a,widget.openDocumentEdit);
                    },
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Random r = Random();

  Widget rectangleWidget(Event ctx,Function(List<XFile>) openDocumentEdit) {
    return InkWell(
      onTap: () async {
        showDialog(
                context: context,
                builder: (BuildContext context) {
                  return DocumentVersionList(
                      documentName: (ctx.attachedDocumentName ?? ''),
                      openDocumentEdit: openDocumentEdit);
                },
              );
        Clipboard.setData(ClipboardData(text: '''
${ctx.info}
${ctx.eventType ?? ""} 
${ctx.createDate ?? ""}
${ctx.creatorEmployeeName ?? ""}
${ctx.companyName ?? ""}
${ctx.attachedDocumentName ?? ""}
${ctx.attachedDocumentVersion ?? ""}
'''));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Событие скопировано в буфер обмена')),
        );
      },
      child: Tooltip(
        richMessage: WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Container(
              padding: EdgeInsets.all(10),
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text('''
${ctx.info}
${ctx.eventType ?? ""} 
${ctx.createDate ?? ""}
${ctx.creatorEmployeeName ?? ""}
${ctx.companyName ?? ""}
${ctx.attachedDocumentName ?? ""}
${ctx.attachedDocumentVersion ?? ""}
'''),
            )),
        child: Container(
            width: 150,
            height: 100,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [
                BoxShadow(
                    color: Color.fromRGBO(0, 255, 157, 1), spreadRadius: 1),
              ],
            ),
            child: Text(
              '${ctx.info}',
              overflow: TextOverflow.fade,
              maxLines: 5,
            )),
      ),
    );
  }

  final Graph graph = Graph()..isTree = true;
  BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration();

  @override
  void initState() {
    //Вершина графа
    List<IndexPair> edges = [];
    int parentNode = widget.events.indexWhere(
        (element) => (element.prevEvent == "" || element.prevEvent == null));
    getPairs(parentNode, widget.events, edges);
    List<Node> nodes = [];
    if (edges.isNotEmpty && widget.events.isNotEmpty) {
      for (var event in widget.events) {
        nodes.add(Node.Id(event));
      }
      for (var edge in edges) {
        graph.addEdge(nodes[edge.parent], nodes[edge.child]);
      }
    }
    builder
      ..siblingSeparation = (100)
      ..levelSeparation = (150)
      ..subtreeSeparation = (150)
      ..orientation = (BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM);
  }
}

Widget createNode(String nodeText) {
  return Container(
    padding: EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.red,
      border: Border.all(color: Colors.white, width: 1),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Center(
      child: Text(
        nodeText,
        style: TextStyle(fontSize: 10),
      ),
    ),
  );
}

IndexPair? getPairs(
    int parentIndex, List<Event> events, List<IndexPair> pairs) {
  //Выход из рекурсии
  if (events[parentIndex].nextEvent == "" ||
      events[parentIndex].nextEvent == null) {
    return null;
  } else {
    List<String> childList = events[parentIndex].nextEvent!.split(';').toList();
    for (var nextEventInfo in childList) {
      if (nextEventInfo != "") {
        int childIndex =
            events.indexWhere((event) => event.info == nextEventInfo);
        pairs.add(IndexPair(parentIndex, childIndex));
        getPairs(childIndex, events, pairs);
      }
    }
  }
}
