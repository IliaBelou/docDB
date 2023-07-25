import 'package:docdb/src/bloc/events/bloc/event_graph_bloc.dart';
import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import '/src/models/event.dart';
import 'dart:math';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:cross_file/cross_file.dart';
import '/src/view/documentsPage/document_version_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/src/resources/repository.dart';
import '/src/view/eventsPage/event_edit_form.dart';

class TreeViewPage extends StatefulWidget {
  const TreeViewPage(
      {Key? key,
      required this.openDocumentEdit,
      required this.selectedEventName})
      : super(key: key);
  final Function(List<XFile>) openDocumentEdit;
  final String selectedEventName;
  @override
  _TreeViewPageState createState() => _TreeViewPageState();
}

class _TreeViewPageState extends State<TreeViewPage> {
  
  Graph graph = Graph()..isTree = true;
  BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EventDependencyGraphBloc(
        dataRepository: context.read<Repository>(),
      )
        ..add(const EventDependencyGraphEventSubscription())
        ..add(EventDependencyGraphInit(widget.selectedEventName)),
      child: BlocBuilder<EventDependencyGraphBloc, EventDependencyGraphState>(
        builder: (context, state) {
          if (state.status == EventDependencyGraphStatus.success) {
            //Вершина графа
            graph = Graph()..isTree = true;
            List<Node> nodes = [];
            if (state.dependencyGraphPairs.isNotEmpty &&
                state.dependencyGraphEvents.isNotEmpty) {
              debugPrint("notEmptyGraph, name = ${widget.selectedEventName}");
              for (var event in state.dependencyGraphEvents) {
                nodes.add(Node.Id(event));
              }
              for (var edge in state.dependencyGraphPairs) {
                graph.addEdge(nodes[edge.parent], nodes[edge.child]);
              }
            }
            builder
              ..siblingSeparation = (100)
              ..levelSeparation = (150)
              ..subtreeSeparation = (150)
              ..orientation =
                  (BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM);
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
                            decoration: const InputDecoration(
                                labelText: "Расстояние между нодами"),
                            onChanged: (text) {
                              builder.siblingSeparation =
                                  int.tryParse(text) ?? 100;
                              setState(() {});
                            },
                          ),
                        ),
                        Container(
                          width: 100,
                          child: TextFormField(
                            initialValue: builder.levelSeparation.toString(),
                            decoration: const InputDecoration(
                                labelText: "Расстоние между уровнями"),
                            onChanged: (text) {
                              builder.levelSeparation =
                                  int.tryParse(text) ?? 100;
                              setState(() {});
                            },
                          ),
                        ),
                        Container(
                          width: 100,
                          child: TextFormField(
                            initialValue: builder.subtreeSeparation.toString(),
                            decoration: const InputDecoration(
                                labelText: "Расстояние между ветками"),
                            onChanged: (text) {
                              builder.subtreeSeparation =
                                  int.tryParse(text) ?? 100;
                              setState(() {});
                            },
                          ),
                        ),
                        Container(
                          width: 100,
                          child: TextFormField(
                            initialValue: builder.orientation.toString(),
                            decoration:
                                const InputDecoration(labelText: "Ориентация"),
                            onChanged: (text) {
                              builder.orientation = int.tryParse(text) ?? 100;
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: InteractiveViewer(
                          constrained: false,
                          boundaryMargin: const EdgeInsets.all(100),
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
                              return rectangleWidget(
                                  a, widget.openDocumentEdit);
                            },
                          )),
                    ),
                  ],
                ),
              ),
            );
          } else if (state.status == EventDependencyGraphStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          } else {
            return const AlertDialog(
              title: Text('У события нет зависимостей'),
            );
          }
        },
      ),
    );
  }

  Random r = Random();

  Widget rectangleWidget(Event ctx, Function(List<XFile>) openDocumentEdit) {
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
Имя: ${ctx.info}
Тип события: ${ctx.eventType ?? ""} 
Дата создания: ${ctx.createDate ?? ""}
Пользователь: ${ctx.creatorEmployeeName ?? ""}
Компания: ${ctx.companyName ?? ""}
Вложенный документ: ${ctx.attachedDocumentName ?? ""}
Примечание: ${ctx.notation ?? ""}
'''));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Событие скопировано в буфер обмена')),
        );
      },onDoubleTap: () async {
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return EventAddDialog(
                parentEventName: ctx.info ?? "",openDocumentEdit: openDocumentEdit,
              );
            },
          );
      },
      child: Tooltip(
        richMessage: WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Container(
              padding: const EdgeInsets.all(10),
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text('''
Имя: ${ctx.info}
Тип события: ${ctx.eventType ?? ""} 
Дата создания: ${ctx.createDate ?? ""}
Пользователь: ${ctx.creatorEmployeeName ?? ""}
Компания: ${ctx.companyName ?? ""}
Вложенный документ: ${ctx.attachedDocumentName ?? ""}
Примечание: ${ctx.notation ?? ""}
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

}

Widget createNode(String nodeText) {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.red,
      border: Border.all(color: Colors.white, width: 1),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Center(
      child: Text(
        nodeText,
        style: const TextStyle(fontSize: 10),
      ),
    ),
  );
}
