import '../models/todo.dart';
import 'todo_database.dart';

class TodoSeeder {
  static Future<void> seedDatabase({bool force = false}) async {
    final database = TodoDatabase();

    // Si force es true, reiniciar la base de datos
    if (force) {
      await database.resetDatabase();
    }

    // Verificar si ya hay datos
    final existingTodos = await database.getAllTodos();
    if (existingTodos.isNotEmpty && !force) {
      return; // Ya hay datos, no sembrar
    }
    final todos = [
      Todo(
        title: 'Completar proyecto de Flutter',
        description:
            'Terminar la aplicación TODO con todas las características',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 3)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Revisar código del equipo',
        description: 'Code review de los cambios en la rama principal',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Documentar API REST',
        description: 'Crear documentación completa de los endpoints',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 7)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Organizar reunión de equipo',
        description: 'Agendar reunión semanal con el equipo de desarrollo',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Actualizar dependencias',
        description: 'Revisar y actualizar todas las librerías del proyecto',
        priority: Priority.low,
        dueDate: DateTime.now().add(const Duration(days: 10)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Escribir tests unitarios',
        description: 'Crear pruebas para los módulos principales',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 4)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Diseñar interfaz de usuario',
        description: 'Crear mockups de las nuevas pantallas',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 8)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Investigar nueva librería',
        description:
            'Evaluar características de la librería X para el proyecto',
        priority: Priority.low,
        dueDate: DateTime.now().add(const Duration(days: 14)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Corregir bug en login',
        description: 'El formulario de login no valida correctamente',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 1)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Optimizar base de datos',
        description: 'Agregar índices y optimizar queries lentas',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 6)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Backup de datos',
        description:
            'Realizar copia de seguridad de la base de datos producción',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Reportes mensuales',
        description: 'Generar reportes de uso y estadísticas',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 9)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Training para nuevos miembros',
        description: 'Capacitar al nuevo desarrollador en el stack',
        priority: Priority.low,
        dueDate: DateTime.now().add(const Duration(days: 12)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Configurar CI/CD',
        description: 'Implementar pipeline automático de deploy',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Revisar seguridad',
        description: 'Auditar vulnerabilidades de seguridad en la aplicación',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 3)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Hacer compras para oficina',
        description: 'Comprar suministros de oficina',
        priority: Priority.low,
        dueDate: DateTime.now().add(const Duration(days: 15)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Enviar propuesta al cliente',
        description: 'Preparar y enviar propuesta para nuevo proyecto',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 4)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Limpiar código base',
        description: 'Refactorizar y limpiar código duplicado',
        priority: Priority.low,
        dueDate: DateTime.now().add(const Duration(days: 11)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Llamada con stakeholders',
        description: 'Presentar avances del proyecto',
        priority: Priority.medium,
        dueDate: DateTime.now().add(const Duration(days: 6)),
        createdAt: DateTime.now(),
      ),
      Todo(
        title: 'Preparar ambiente producción',
        description: 'Configurar servidores y servicios en producción',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now(),
      ),
    ];

    for (final todo in todos) {
      await database.insertTodo(todo);
    }
  }
}
