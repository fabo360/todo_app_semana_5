import 'package:flutter/material.dart';
import 'package:todo_app/models/task.dart';
import 'package:todo_app/screens/add_task_screen.dart';
import 'package:todo_app/screens/task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> tareas = [
    Task('Estudiar Flutter'),
    Task('Hacer compras'),
    Task('Revisar correos'),
    Task('Leer un libro'),
    Task('Practicar ejercicios'),
  ];

  void _eliminarTarea(int index) {
    final borrada = tareas[index];
    setState(() => tareas.removeAt(index));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tarea eliminada: ${borrada.title}'),
        action: SnackBarAction(
          label: 'DESHACER',
          onPressed: () => setState(() => tareas.insert(index, borrada)),
        ),
      ),
    );
  }

  Future<void> _irANuevaTarea() async {
    final String? titulo = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (titulo != null && titulo.trim().isNotEmpty) {
      setState(() => tareas.add(Task(titulo.trim())));
    }
  }

  Future<void> _irADetalle(Task t) async {
    final bool? refresh = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: t)),
    );
    if (refresh == true) setState(() {});
  }

  void _toggleDone(int index, bool? value) {
    setState(() => tareas[index].done = value ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tareas'),
        backgroundColor: Colors.deepPurple,
      ),
      body: tareas.isEmpty
          ? const Center(child: Text('No hay tareas. ¡Agrega la primera!'))
          : ListView.builder(
              itemCount: tareas.length,
              itemBuilder: (context, index) {
                final t = tareas[index];
                return Dismissible(
                  key: ValueKey('task-${t.title}-$index'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => _eliminarTarea(index),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: Checkbox(
                        value: t.done,
                        onChanged: (v) => _toggleDone(index, v),
                      ),
                      title: Text(
                        t.title,
                        style: TextStyle(
                          decoration:
                              t.done ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Eliminar',
                        onPressed: () => _eliminarTarea(index),
                      ),
                      onTap: () => _irADetalle(t),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _irANuevaTarea,
        child: const Icon(Icons.add),
      ),
    );
  }
}

