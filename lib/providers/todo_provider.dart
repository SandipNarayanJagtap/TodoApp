import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../database/dabase_helper.dart';
import '../model/todo_model.dart';

class TodoProvider with ChangeNotifier {
  List<Todo> _todos = [];
  List<Todo> _filteredTodos = []; // Private

  List<Todo> get todos => _todos;
  List<Todo> get filteredTodos => _filteredTodos; // Public getter

  Timer? _timer;

  TodoProvider() {
    loadTodos();
    _startGlobalTimer();
  }

  Future<void> loadTodos() async {
    _todos = await DatabaseHelper.instance.getTodos();
    _filteredTodos = _todos; // Initial full list
    notifyListeners();
  }

  void addTodo(Todo todo) async {
    int id = await DatabaseHelper.instance.insertTodo(todo);
    todo.id = id;
    _todos.add(todo);
    _filteredTodos = _todos;
    notifyListeners();
    _sendNotification('New Todo Added', '${todo.title} has been added.');
  }

  void updateTodo(Todo todo) async {
    await DatabaseHelper.instance.updateTodo(todo);
    int index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) _todos[index] = todo;
    _filteredTodos = _todos;
    notifyListeners();
    _sendNotification('Todo Updated', '${todo.title} status: ${todo.status}');
  }

  void deleteTodo(int id) async {
    await DatabaseHelper.instance.deleteTodo(id);
    _todos.removeWhere((t) => t.id == id);
    _filteredTodos = _todos;
    notifyListeners();
    _sendNotification('Todo Deleted', 'A todo has been deleted.');
  }

  void startTodo(Todo todo) {
    if (todo.remainingTime! > 0 && !todo.isRunning) {
      todo.isRunning = true;
      todo.status = 'In-Progress';
      updateTodo(todo);
    }
  }

  void pauseTodo(Todo todo) {
    if (todo.isRunning) {
      todo.isRunning = false;
      todo.status = 'In-Progress'; // पॉज्ड लेकिन इन-प्रोग्रेस
      updateTodo(todo);
    }
  }

  void stopTodo(Todo todo) {
    todo.isRunning = false;
    todo.status = 'Done';
    todo.remainingTime = 0;
    updateTodo(todo);
    _sendNotification('Todo Completed', '${todo.title} is done!');
  }

  void _startGlobalTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      for (var todo in _todos) {
        if (todo.isRunning && todo.remainingTime! > 0) {
          todo.remainingTime = todo.remainingTime! - 1;
          if (todo.remainingTime == 0) {
            stopTodo(todo);
          }
        }
      }
      notifyListeners();
    });
  }

  void searchTodos(String query) {
    if (query.isEmpty) {
      _filteredTodos = List.from(_todos); // Full list copy
    } else {
      _filteredTodos = _todos.where((todo) => todo.title.toLowerCase().contains(query.toLowerCase())).toList();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _sendNotification(String title, String body) async {
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'todo_channel_id', 'Todo Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(0, title, body, platformChannelSpecifics);
  }
}

