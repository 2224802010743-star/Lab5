import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<TodoModel> _todos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    setState(() => _loading = true);
    final data = await ApiService.getTodos();
    setState(() {
      _todos = data.map((j) => TodoModel.fromJson(j)).toList();
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await ApiService.removeToken();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _showTodoDialog({TodoModel? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl  = TextEditingController(text: existing?.description ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: Text(
          existing == null ? 'Add Todo' : 'Edit Todo',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogField(titleCtrl, 'Title'),
            const SizedBox(height: 12),
            _dialogField(descCtrl, 'Description', maxLines: 3),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE94560)),
            onPressed: () async {
              Navigator.pop(ctx);
              if (existing == null) {
                await ApiService.createTodo(
                    titleCtrl.text.trim(), descCtrl.text.trim());
              } else {
                await ApiService.updateTodo(
                    existing.id, titleCtrl.text.trim(), descCtrl.text.trim());
              }
              _loadTodos();
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTodo(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Delete Todo',
            style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE94560)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ApiService.deleteTodo(id);
      _loadTodos();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending   = _todos.where((t) => !t.isCompleted).length;
    final completed = _todos.where((t) => t.isCompleted).length;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('My Todos',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white54),
            onPressed: _logout,
          )
        ],
      ),

      body: Column(
        children: [
          // Stats bar
          Container(
            color: const Color(0xFF0F3460),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat('Total', _todos.length.toString()),
                _stat('Pending', pending.toString(), color: const Color(0xFFE94560)),
                _stat('Done', completed.toString(), color: Colors.greenAccent),
              ],
            ),
          ),

          // Todo list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(
                    color: Color(0xFFE94560)))
                : _todos.isEmpty
                    ? const Center(
                        child: Text('No todos yet. Tap + to add one!',
                            style: TextStyle(color: Colors.white38)))
                    : RefreshIndicator(
                        onRefresh: _loadTodos,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _todos.length,
                          itemBuilder: (_, i) => _todoCard(_todos[i]),
                        ),
                      ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE94560),
        onPressed: () => _showTodoDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _todoCard(TodoModel todo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: todo.isCompleted
              ? Colors.greenAccent.withOpacity(0.3)
              : const Color(0xFF0F3460),
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: GestureDetector(
          onTap: () async {
            await ApiService.toggleComplete(todo.id);
            _loadTodos();
          },
          child: Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: todo.isCompleted
                  ? Colors.greenAccent
                  : Colors.transparent,
              border: Border.all(
                color: todo.isCompleted
                    ? Colors.greenAccent
                    : Colors.white38,
                width: 2,
              ),
            ),
            child: todo.isCompleted
                ? const Icon(Icons.check, size: 18, color: Colors.black)
                : null,
          ),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            color: todo.isCompleted ? Colors.white38 : Colors.white,
            fontWeight: FontWeight.bold,
            decoration: todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: todo.description.isNotEmpty
            ? Text(todo.description,
                style: const TextStyle(color: Colors.white38, fontSize: 13))
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white38),
              onPressed: () => _showTodoDialog(existing: todo),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFFE94560)),
              onPressed: () => _deleteTodo(todo.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, {Color color = Colors.white}) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _dialogField(TextEditingController c, String label,
      {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF1A1A2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
