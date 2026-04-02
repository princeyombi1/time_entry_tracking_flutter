import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_model.dart';
import 'package:time_tracker/models/task_model.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Center(child: Text("Manage Tasks"),),
      ),
      body: Consumer<TimeEntryProvider>(
          builder: (context, provider, child){
            return ListView.builder(
                itemCount: provider.tasks.length,
                itemBuilder: (context, index){
                  final task = provider.tasks[index];
                  return ListTile(
                    title: Text(task.name),
                    trailing: Icon(Icons.delete, color: Colors.red,),
                    onTap: (){
                      provider.removeTask(task.id);
                    },
                  );
                }
            );
          }
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: _showDialogTask,
        child: Icon(Icons.add, color: Colors.white,),
      ),
    );
  }

  void _showDialogTask(){
    final TextEditingController _taskController = TextEditingController();
    showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text('Add Project'),
            content: TextField(
              controller: _taskController,
              decoration: InputDecoration(
                  label: Text("Task Name"),
                  border: OutlineInputBorder()
              ),
            ),
            actions: [
              TextButton(
                  onPressed: (){
                    Navigator.of(context).pop();
                  },
                  child: Text("Cancel")
              ),
              TextButton(
                  onPressed: (){
                    final taskName = _taskController.text.trim();
                    if(taskName.isNotEmpty){
                      final task = Task(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          name: taskName
                      );
                      Provider.of<TimeEntryProvider>(context, listen: false).addTask(task);
                    }
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Task added succefully"))
                    );
                  },
                  child: Text("Add")
              ),
            ],
          );
        }
    );
  }
}