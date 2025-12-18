import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/todo_model.dart';
import '../providers/todo_provider.dart';
import 'todo_form_bottom_sheet.dart';

class TodoDetailsScreen extends StatelessWidget {
  final Todo todo;

  const TodoDetailsScreen({super.key, required this.todo});

  String _formatTime(int seconds) {
    int min = seconds ~/ 60;
    int sec = seconds % 60;
    return '$min: ${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(todo.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white,),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) => TodoFormBottomSheet(todo: todo),
              );
            },
          ),
        ],
      ),
      body: Container(
        margin: EdgeInsets.only(left: 15, right: 15, top: 10),

        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text('Description: ${todo.description}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                Text('Status: ${todo.status}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                Text('Remaining Time: ${_formatTime(todo.remainingTime!)}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 20),

                //TODO: Start, Pause, Done Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => provider.startTodo(todo),
                        child: Container(
                          width: 70,
                          height: 60,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.black, width: 1),
                              borderRadius: BorderRadius.circular(15)
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.play_arrow, size: 30, color: Colors.green),
                              SizedBox(height: 2,),
                              Text('Start Timer', style: TextStyle(color: Colors.black),)
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 15,),

                    Expanded(
                      child: GestureDetector(
                        onTap: () => provider.pauseTodo(todo),
                        child: Container(
                          width: 70,
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1),
                              borderRadius: BorderRadius.circular(15)
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.pause, size: 30, color: Colors.orange),
                              SizedBox(height: 2,),
                              Text('Pause Timer', style: TextStyle(color: Colors.black),)
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 15,),

                    Expanded(
                      child: GestureDetector(
                        onTap: () => provider.stopTodo(todo),
                        child: Container(
                          width: 70,
                          height: 60,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.black, width: 1),
                            borderRadius: BorderRadius.circular(15)
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.stop, size: 30, color: Colors.red),
                              SizedBox(height: 2,),
                              Text('Done Status', style: TextStyle(color: Colors.black),)
                            ],
                          ),
                        ),
                      ),
                    ),




                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}