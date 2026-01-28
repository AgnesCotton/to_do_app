import 'package:flutter/material.dart';
import '../models/todo.dart';

// 可复用的 Todo 行展示组件
class TodoItem extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?> onChanged;

  const TodoItem({super.key, required this.todo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: todo.done,
      onChanged: onChanged,
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.done ? TextDecoration.lineThrough : null,
        ),
      ),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
