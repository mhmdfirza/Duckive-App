import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/task.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  _TaskListScreenState createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Task> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await DatabaseHelper.instance.getAllTasks();
      setState(() {
        _tasks = tasks.map((map) => Task.fromMap(map)).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading tasks: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addTask() async {
    final result = await showDialog<Task>(
      context: context,
      builder: (context) => TaskFormDialog(),
    );

    if (result != null) {
      await DatabaseHelper.instance.createTask(result.toMap());
      _loadTasks();
    }
  }

  Future<void> _updateTaskStatus(Task task, String newStatus) async {
    await DatabaseHelper.instance.updateTaskStatus(task.id!, newStatus);
    _loadTasks();
  }

  Future<void> _updateTaskPriority(Task task, String newPriority) async {
    await DatabaseHelper.instance.updateTaskPriority(task.id!, newPriority);
    _loadTasks();
  }

  Future<void> _deleteTask(Task task) async {
    await DatabaseHelper.instance.deleteTask(task.id!);
    _loadTasks();
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case DatabaseHelper.PRIORITY_URGENT:
        return Colors.red;
      case DatabaseHelper.PRIORITY_HIGH:
        return Colors.orange;
      case DatabaseHelper.PRIORITY_MEDIUM:
        return Colors.blue;
      case DatabaseHelper.PRIORITY_LOW:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case DatabaseHelper.STATUS_COMPLETED:
        return Colors.green;
      case DatabaseHelper.STATUS_IN_PROGRESS:
        return Colors.blue;
      case DatabaseHelper.STATUS_PENDING:
        return Colors.orange;
      case DatabaseHelper.STATUS_NOT_STARTED:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Task')),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                itemCount: _tasks.length,
                itemBuilder: (context, index) {
                  final task = _tasks[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration:
                              task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.description),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getPriorityColor(task.priority),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  task.priority,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(task.status),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  task.status,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        itemBuilder:
                            (context) => [
                              PopupMenuItem(
                                child: const Text('Ubah Status'),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder:
                                        (context) => AlertDialog(
                                          title: const Text('Ubah Status'),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ListTile(
                                                title: const Text(
                                                  'Belum Dimulai',
                                                ),
                                                onTap: () {
                                                  _updateTaskStatus(
                                                    task,
                                                    DatabaseHelper
                                                        .STATUS_NOT_STARTED,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              ListTile(
                                                title: const Text(
                                                  'Dalam Proses',
                                                ),
                                                onTap: () {
                                                  _updateTaskStatus(
                                                    task,
                                                    DatabaseHelper
                                                        .STATUS_IN_PROGRESS,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              ListTile(
                                                title: const Text('Ditunda'),
                                                onTap: () {
                                                  _updateTaskStatus(
                                                    task,
                                                    DatabaseHelper
                                                        .STATUS_PENDING,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              ListTile(
                                                title: const Text('Selesai'),
                                                onTap: () {
                                                  _updateTaskStatus(
                                                    task,
                                                    DatabaseHelper
                                                        .STATUS_COMPLETED,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                  );
                                },
                              ),
                              PopupMenuItem(
                                child: const Text('Ubah Prioritas'),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder:
                                        (context) => AlertDialog(
                                          title: const Text('Ubah Prioritas'),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ListTile(
                                                title: const Text('Rendah'),
                                                onTap: () {
                                                  _updateTaskPriority(
                                                    task,
                                                    DatabaseHelper.PRIORITY_LOW,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              ListTile(
                                                title: const Text('Menengah'),
                                                onTap: () {
                                                  _updateTaskPriority(
                                                    task,
                                                    DatabaseHelper
                                                        .PRIORITY_MEDIUM,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              ListTile(
                                                title: const Text('Tinggi'),
                                                onTap: () {
                                                  _updateTaskPriority(
                                                    task,
                                                    DatabaseHelper
                                                        .PRIORITY_HIGH,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              ListTile(
                                                title: const Text('Urgent'),
                                                onTap: () {
                                                  _updateTaskPriority(
                                                    task,
                                                    DatabaseHelper
                                                        .PRIORITY_URGENT,
                                                  );
                                                  Navigator.pop(context);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                  );
                                },
                              ),
                              PopupMenuItem(
                                child: const Text('Hapus'),
                                onTap: () {
                                  _deleteTask(task);
                                },
                              ),
                            ],
                      ),
                    ),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TaskFormDialog extends StatefulWidget {
  @override
  _TaskFormDialogState createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late String _priority;
  late String _status;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _priority = DatabaseHelper.PRIORITY_MEDIUM;
    _status = DatabaseHelper.STATUS_NOT_STARTED;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Task Baru'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                onSaved: (value) => _description = value ?? '',
              ),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Prioritas'),
                items: [
                  DropdownMenuItem(
                    value: DatabaseHelper.PRIORITY_LOW,
                    child: const Text('Rendah'),
                  ),
                  DropdownMenuItem(
                    value: DatabaseHelper.PRIORITY_MEDIUM,
                    child: const Text('Menengah'),
                  ),
                  DropdownMenuItem(
                    value: DatabaseHelper.PRIORITY_HIGH,
                    child: const Text('Tinggi'),
                  ),
                  DropdownMenuItem(
                    value: DatabaseHelper.PRIORITY_URGENT,
                    child: const Text('Urgent'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _priority = value!);
                },
              ),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  DropdownMenuItem(
                    value: DatabaseHelper.STATUS_NOT_STARTED,
                    child: const Text('Belum Dimulai'),
                  ),
                  DropdownMenuItem(
                    value: DatabaseHelper.STATUS_IN_PROGRESS,
                    child: const Text('Dalam Proses'),
                  ),
                  DropdownMenuItem(
                    value: DatabaseHelper.STATUS_PENDING,
                    child: const Text('Ditunda'),
                  ),
                  DropdownMenuItem(
                    value: DatabaseHelper.STATUS_COMPLETED,
                    child: const Text('Selesai'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _status = value!);
                },
              ),
              ListTile(
                title: const Text('Tanggal Jatuh Tempo'),
                subtitle: Text(_dueDate?.toString() ?? 'Belum ditentukan'),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => _dueDate = date);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              final task = Task(
                title: _title,
                description: _description,
                priority: _priority,
                status: _status,
                isCompleted: false,
                dueDate: _dueDate,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              Navigator.pop(context, task);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
