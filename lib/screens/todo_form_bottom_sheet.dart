import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/todo_model.dart';
import '../providers/todo_provider.dart';

class TodoFormBottomSheet extends StatefulWidget {
  final Todo? todo;

  const TodoFormBottomSheet({super.key, this.todo});

  @override
  _TodoFormBottomSheetState createState() => _TodoFormBottomSheetState();
}

class _TodoFormBottomSheetState extends State<TodoFormBottomSheet> {

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  int _minutes = 0;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();

    _titleController =
        TextEditingController(text: widget.todo?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.todo?.description ?? '');

    if (widget.todo != null) {
      _minutes = widget.todo!.timeInSeconds ~/ 60;
      _seconds = widget.todo!.timeInSeconds % 60;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context, listen: false);

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              ///TODO: TITLE
              Text(
                widget.todo == null ? 'Add Todo' : 'Update Todo',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              //TODO: TITLE
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Title',
                  focusedBorder: OutlineInputBorder(
                    // borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.deepPurple,
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    // borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.grey,
                      width: 1,
                    ),
                  ),
                ),
                validator: (value) =>
                value!.isEmpty ? 'Enter title' : null,
              ),

              const SizedBox(height: 10),

              //TODO: DESCRIPTION
              TextFormField(
                controller: _descriptionController,
                decoration:  const InputDecoration(
                    labelText: 'Description',
                  focusedBorder: OutlineInputBorder(
                    // borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.deepPurple,
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    // borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Colors.grey,
                      width: 1,
                    ),
                  ),
                ),
                validator: (value) =>
                value!.isEmpty ? 'Enter description' : null,
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue:
                      widget.todo != null ? _minutes.toString() : '',
                      keyboardType: TextInputType.number,
                      decoration:
                      const InputDecoration(
                        labelText: 'Minutes',
                        focusedBorder: OutlineInputBorder(
                          // borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          // borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Colors.grey,
                            width: 1,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        _minutes = int.tryParse(value) ?? 0;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue:
                      widget.todo != null ? _seconds.toString() : '',
                      keyboardType: TextInputType.number,
                      decoration:
                      const InputDecoration(
                          labelText: 'Seconds',
                        focusedBorder: OutlineInputBorder(
                          // borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Colors.deepPurple,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          // borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Colors.grey,
                            width: 1,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        _seconds = int.tryParse(value) ?? 0;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// 🔹 ACTION BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    child: Text(
                        widget.todo == null ? 'Save' : 'Update'),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        int totalSeconds =
                            (_minutes * 60) + _seconds;

                        if (widget.todo == null) {
                          // 🔥 ADD
                          provider.addTodo(
                            Todo(
                              title: _titleController.text,
                              description:
                              _descriptionController.text,
                              timeInSeconds: totalSeconds,
                            ),
                          );
                        } else {
                          // 🔥 UPDATE
                          widget.todo!
                            ..title = _titleController.text
                            ..description =
                                _descriptionController.text
                            ..timeInSeconds = totalSeconds
                            ..remainingTime = totalSeconds;

                          provider.updateTodo(widget.todo!);
                        }

                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

}