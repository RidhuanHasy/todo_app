import 'package:flutter/material.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
      ),
      body: const Center(
        child: Text(
          'ToDo List Screen Placeholder',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}