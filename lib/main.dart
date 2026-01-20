import 'package:flutter/material.dart';
import 'screens/assignment1.dart';
import 'screens/assignment3.dart';
import 'screens/assignment4.dart';
import 'screens/assignment5.dart';

void main() {
  runApp(FlutterShciProjectApp());
}

class FlutterShciProjectApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter SHCI Project',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MainMenu(),
    );
  }
}

class MainMenu extends StatelessWidget {
  final List<_AssignmentItem> assignments = [
    _AssignmentItem(title: 'Assignment 1', widget: Assignment1()),
    _AssignmentItem(title: 'Assignment 3', widget: Assignment3()),
    _AssignmentItem(title: 'Assignment 4', widget: Assignment4()),
    _AssignmentItem(title: 'Assignment 5', widget: Assignment5()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('SHCI Assignments')),
      body: ListView.builder(
        itemCount: assignments.length,
        itemBuilder: (context, index) {
          final assignment = assignments[index];
          return Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            child: ElevatedButton(
              child: Text(assignment.title),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => assignment.widget),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _AssignmentItem {
  final String title;
  final Widget widget;

  _AssignmentItem({required this.title, required this.widget});
}
