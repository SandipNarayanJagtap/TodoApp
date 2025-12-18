class Todo {
  int? id;
  String title;
  String description;
  String status;
  int timeInSeconds;
  int remainingTime;
  bool isRunning;
  DateTime createdAt;

  Todo({
    this.id,
    required this.title,
    required this.description,
    this.status = 'TODO',
    required this.timeInSeconds,
    int? remainingTime,
    this.isRunning = false,
    DateTime? createdAt,
  })  : remainingTime = remainingTime ?? timeInSeconds,
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'timeInSeconds': timeInSeconds,
      'remainingTime': remainingTime,
      'isRunning': isRunning ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      status: map['status'],
      timeInSeconds: map['timeInSeconds'],
      remainingTime: map['remainingTime'],
      isRunning: map['isRunning'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

