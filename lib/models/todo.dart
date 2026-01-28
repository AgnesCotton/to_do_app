// Todo 模型，包含序列化与简单字段
class Todo {
  String id; // 唯一 id
  String title; // 待办内容
  bool done; // 是否完成

  Todo({required this.id, required this.title, this.done = false});

  // 从 json/map 创建
  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
    );
  }

  // 转为 json map
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
      };
}
