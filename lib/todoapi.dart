import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List todos = [];
  final TextEditingController _todoController = TextEditingController();
  bool isLoading = false;


  Future<void> fetchTodos() async {
    setState(() => isLoading = true);
    final response = await http.get(Uri.parse('https://dummyjson.com/todos'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        todos = data['todos'];
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to fetch todos")));
    }
    setState(() => isLoading = false);
  }


  Future<void> createTodo(String todoText) async {
    final response = await http.post(
      Uri.parse('https://dummyjson.com/todos/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'todo': todoText, 'completed': false, 'userId': 1}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final newTodo = jsonDecode(response.body);
      setState(() {
        todos.insert(0, newTodo);
      });
      _todoController.clear();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to add todo")));
    }
  }

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todo List", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _todoController,
                          decoration: const InputDecoration(
                            hintText: "Enter a new todo...",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (_todoController.text.isNotEmpty) {
                            createTodo(_todoController.text);
                          }
                        },
                        child: const Text("Add"),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      return ListTile(
                        leading: Icon(
                          todo['completed']
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: todo['completed'] ? Colors.green : Colors.grey,
                        ),
                        title: Text(todo['todo']),
                        subtitle: Text("User ID: ${todo['userId']}"),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
