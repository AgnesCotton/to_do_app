import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import '../widgets/todo_item.dart';

// 主页面：显示待办列表、添加、切换完成、删除，使用 shared_preferences 做简单持久化
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Todo> _todos = [];
  final TextEditingController _ctrl = TextEditingController();
  late SharedPreferences _prefs;
  final String _kStorageKey = 'todos_v1';

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  // 载入已保存的待办
  Future<void> _loadTodos() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_kStorageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final List list = jsonDecode(raw) as List;
        setState(() {
          _todos.clear();
          _todos.addAll(list.map((e) => Todo.fromJson(Map<String, dynamic>.from(e))));
        });
      } catch (_) {
        // ignore json error
      }
    }
  }

  // 保存到 local
  Future<void> _saveTodos() async {
    final raw = jsonEncode(_todos.map((e) => e.toJson()).toList());
    await _prefs.setString(_kStorageKey, raw);
  }

  // 添加一个待办
  void _addTodo() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final todo = Todo(id: DateTime.now().millisecondsSinceEpoch.toString(), title: text);
    setState(() {
      _todos.insert(0, todo);
      _ctrl.clear();
    });
    _saveTodos();
  }

  // 切换完成状态
  void _toggleDone(Todo t, bool? val) {
    setState(() {
      t.done = val ?? false;
    });
    _saveTodos();
  }

  // 删除
  void _deleteTodoAt(int index) {
    setState(() {
      _todos.removeAt(index);
    });
    _saveTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('简易 Todo'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(hintText: '输入新的待办并按添加'),
                    onSubmitted: (_) => _addTodo(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTodo,
                  child: const Text('添加'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _todos.isEmpty
                  ? const Center(child: Text('暂无待办，添加一个吧'))
                  : ListView.builder(
                      itemCount: _todos.length,
                      itemBuilder: (context, index) {
                        final todo = _todos[index];
                        return Dismissible(
                          key: ValueKey(todo.id),
                          background: Container(color: Colors.red, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 16), child: const Icon(Icons.delete, color: Colors.white)),
                          secondaryBackground: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
                          onDismissed: (_) => _deleteTodoAt(index),
                          child: TodoItem(
                            todo: todo,
                            onChanged: (v) => _toggleDone(todo, v),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
