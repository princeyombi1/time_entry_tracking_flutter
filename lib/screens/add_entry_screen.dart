import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_model.dart';
import 'package:time_tracker/models/task_model.dart';
import 'package:time_tracker/models/time_entry_model.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  DateTime date = DateTime.now();
  String? project;
  String? task;
  final TextEditingController totalTimeController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Center(child: Text("Add Time Entry"),),
      ),
      body: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
          children: [
            Consumer<TimeEntryProvider>(
                builder: (context, provider, child){
                  final projects = provider.projects;
                  return DropdownButtonFormField(
                      decoration: InputDecoration(
                        labelText: 'Project'
                      ),
                      items: projects.map((Project project){
                        return DropdownMenuItem(
                          value: project.id,
                            child: Text(project.name)
                        );
                      }).toList(),
                      onChanged: (String? newProject){
                        setState(() {
                          project = newProject;
                        });
                      }
                  );
                }
            ),
            SizedBox(height: 20,),
            Consumer<TimeEntryProvider>(
                builder: (context, provider, child){
                  final tasks = provider.tasks;
                  return DropdownButtonFormField(
                      decoration: InputDecoration(
                          labelText: 'Task'
                      ),
                      items: tasks.map((Task task){
                        return DropdownMenuItem(
                            value: task.id,
                            child: Text(task.name)
                        );
                      }).toList(),
                      onChanged: (String? newTask){
                        setState(() {
                          task = newTask;
                        });
                      }
                  );
                }
            ),
            SizedBox(height: 20,),
            ListTile(
              title: Text("Date : ${date.toLocal().toString().split(' ')[0]}"),
              subtitle: TextButton(
                  onPressed: () async{
                    final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now()
                    );
                    if(picked != null && picked != date){
                      setState(() {
                        date = picked;
                      });
                    }
                  },
                  child: Text("Select Date", style: TextStyle(color: Colors.blue),)
              ),
            ),
            SizedBox(height: 20,),
            TextField(
              controller: totalTimeController,
              decoration: InputDecoration(
                  labelText: "Total Time (in hours)"
              ),
            ),
            SizedBox(height: 20,),
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                  labelText: "Note"
              ),
            ),
            SizedBox(height: 20,),
            ElevatedButton(
                onPressed: (){
                  final entry = TimeEntry(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      projectId: project!,
                      taskId: task!,
                      date: date,
                      totalTime: int.parse(totalTimeController.text),
                      note: noteController.text
                  );
                  Provider.of<TimeEntryProvider>(context, listen: false).addTimeEntry(entry);
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Time Entry added succefully"))
                  );
                }, 
                child: Text("Save Time Entry")
            )
          ],
      ),
      ),
    );
  }
}