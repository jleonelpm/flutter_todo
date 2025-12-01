import 'package:flutter/material.dart';
import 'models/todo.dart';
import 'services/todo_database.dart';
import 'services/todo_seeder.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TODO App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AppRouter(),
    );
  }
}

class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  bool _showSplash = true;

  void _completeSplash() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(onComplete: _completeSplash);
    }
    return const TodoListPage();
  }
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  late TodoDatabase _database;
  List<Todo> _todos = [];
  List<Todo> _filteredTodos = [];
  String _filterType = 'all'; // all, pending, completed

  @override
  void initState() {
    super.initState();
    _database = TodoDatabase();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await TodoSeeder.seedDatabase(force: false);
    await _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await _database.getAllTodos();
    setState(() {
      _todos = todos;
      _applyFilter();
    });
  }

  void _applyFilter() {
    setState(() {
      if (_filterType == 'pending') {
        _filteredTodos = _todos.where((todo) => !todo.isCompleted).toList();
      } else if (_filterType == 'completed') {
        _filteredTodos = _todos.where((todo) => todo.isCompleted).toList();
      } else {
        _filteredTodos = _todos;
      }
    });
  }

  Future<void> _toggleTodoStatus(Todo todo) async {
    final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
    await _database.updateTodo(updatedTodo);
    await _loadTodos();
  }

  Future<void> _deleteTodo(int id) async {
    await _database.deleteTodo(id);
    await _loadTodos();
  }

  void _showAddEditTodoDialog([Todo? todo]) {
    final titleController = TextEditingController(text: todo?.title ?? '');
    final descriptionController = TextEditingController(
      text: todo?.description ?? '',
    );
    DateTime? selectedDueDate = todo?.dueDate;
    Priority selectedPriority = todo?.priority ?? Priority.medium;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(todo == null ? 'Agregar TODO' : 'Editar TODO'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                // Prioridad
                DropdownButtonFormField<Priority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Prioridad',
                    border: OutlineInputBorder(),
                  ),
                  items: Priority.values.map((Priority priority) {
                    String label = '';
                    switch (priority) {
                      case Priority.low:
                        label = 'Baja';
                        break;
                      case Priority.medium:
                        label = 'Media';
                        break;
                      case Priority.high:
                        label = 'Alta';
                        break;
                    }
                    return DropdownMenuItem<Priority>(
                      value: priority,
                      child: Text(label),
                    );
                  }).toList(),
                  onChanged: (Priority? newValue) {
                    setState(() {
                      selectedPriority = newValue ?? Priority.medium;
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Fecha de vencimiento
                GestureDetector(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDueDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDueDate = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedDueDate == null
                              ? 'Fecha de vencimiento (opcional)'
                              : 'Vencimiento: ${selectedDueDate!.day}/${selectedDueDate!.month}/${selectedDueDate!.year}',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  if (todo == null) {
                    final newTodo = Todo(
                      title: titleController.text,
                      description: descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                      createdAt: DateTime.now(),
                      dueDate: selectedDueDate,
                      priority: selectedPriority,
                    );
                    await _database.insertTodo(newTodo);
                  } else {
                    final updatedTodo = todo.copyWith(
                      title: titleController.text,
                      description: descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                      dueDate: selectedDueDate,
                      priority: selectedPriority,
                    );
                    await _database.updateTodo(updatedTodo);
                  }
                  await _loadTodos();
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Lista de TODOs'),
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'reset') {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Resetear Base de Datos'),
                    content: const Text(
                      '¿Estás seguro de que deseas eliminar todos los TODOs y recargar con datos de ejemplo?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await TodoSeeder.seedDatabase(force: true);
                          await _loadTodos();
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Base de datos reseteada con 20 registros',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Resetear',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'reset',
                child: Text('Resetear con datos de ejemplo'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const <ButtonSegment<String>>[
                      ButtonSegment<String>(label: Text('Todos'), value: 'all'),
                      ButtonSegment<String>(
                        label: Text('Pendientes'),
                        value: 'pending',
                      ),
                      ButtonSegment<String>(
                        label: Text('Completados'),
                        value: 'completed',
                      ),
                    ],
                    selected: <String>{_filterType},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        _filterType = newSelection.first;
                        _applyFilter();
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          // Lista de TODOs
          Expanded(
            child: _filteredTodos.isEmpty
                ? Center(
                    child: Text(
                      _filterType == 'all'
                          ? 'No hay TODOs'
                          : _filterType == 'pending'
                          ? 'No hay TODOs pendientes'
                          : 'No hay TODOs completados',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = _filteredTodos[index];
                      return TodoTile(
                        todo: todo,
                        onToggle: () => _toggleTodoStatus(todo),
                        onDelete: () => _deleteTodo(todo.id!),
                        onEdit: () => _showAddEditTodoDialog(todo),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditTodoDialog(),
        tooltip: 'Agregar TODO',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TodoTile extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
    }
  }

  String _getPriorityLabel(Priority priority) {
    switch (priority) {
      case Priority.low:
        return 'Baja';
      case Priority.medium:
        return 'Media';
      case Priority.high:
        return 'Alta';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            color: todo.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (todo.description != null && todo.description!.isNotEmpty)
              Text(
                todo.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: todo.isCompleted ? Colors.grey : null),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                // Prioridad
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(todo.priority),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getPriorityLabel(todo.priority),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                // Fecha de vencimiento
                if (todo.dueDate != null)
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(todo.dueDate!),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
        trailing: SizedBox(
          width: 100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar TODO'),
                      content: const Text(
                        '¿Estás seguro de que deseas eliminar este TODO?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () {
                            onDelete();
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Eliminar',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
