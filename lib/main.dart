// main.dart
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskPage(),
    );
  }
}

enum TaskStatus { todo, doing, done }

class Task {
  String title;
  TaskStatus status;
  int remainingSeconds;
  Timer? timer;

  Task(this.title)
      : status = TaskStatus.todo,
        remainingSeconds = 25 * 60;
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final List<Task> tasks = [];
  final TextEditingController controller = TextEditingController();

  void addTask() {
    if (controller.text.isEmpty) return;

    setState(() {
      tasks.add(Task(controller.text));
      controller.clear();
    });
  }

  void startPomodoro(Task task) {
    task.timer?.cancel();

    setState(() {
      task.status = TaskStatus.doing;
    });

    task.timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (task.remainingSeconds > 0) {
          task.remainingSeconds--;
        } else {
          timer.cancel();
          task.status = TaskStatus.done;
        }
      });
    });
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Widget buildColumn(TaskStatus status, String title, Color color) {
    final filtered = tasks.where((t) => t.status == status).toList();

    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: filtered.map((task) {
                return Card(
                  color: color.withOpacity(0.15),
                  child: ListTile(
                    title: Text(task.title),
                    subtitle: status == TaskStatus.doing
                        ? Text('Tempo: ${formatTime(task.remainingSeconds)}')
                        : null,
                    trailing: status == TaskStatus.todo
                        ? IconButton(
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => startPomodoro(task),
                          )
                        : status == TaskStatus.done
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pomodoro Tasks')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(labelText: 'Nova tarefa'),
                  ),
                ),
                IconButton(onPressed: addTask, icon: const Icon(Icons.add))
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                children: [
                  buildColumn(TaskStatus.todo, 'To Do', Colors.amber),
                  buildColumn(TaskStatus.doing, 'Doing', Colors.green),
                  buildColumn(TaskStatus.done, 'Done', Colors.blue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
