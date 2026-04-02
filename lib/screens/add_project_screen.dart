import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_model.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Center(child: Text("Manage Project"),),
      ),
      body: Consumer<TimeEntryProvider>(
          builder: (context, provider, child){
            return ListView.builder(
              itemCount: provider.projects.length,
                itemBuilder: (context, index){
                final project = provider.projects[index];
                  return ListTile(
                    title: Text(project.name),
                    trailing: Icon(Icons.delete, color: Colors.red,),
                    onTap: (){
                      provider.removeProject(project.id);
                    },
                  );
                }
            );
          }
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: _showDialogProject,
        child: Icon(Icons.add, color: Colors.white,),
      ),
    );
  }

  void _showDialogProject(){
    final TextEditingController _projectController = TextEditingController();
    showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text('Add Project'),
            content: TextField(
              controller: _projectController,
              decoration: InputDecoration(
                label: Text("Project Name"),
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
                    final projectName = _projectController.text.trim();
                    if(projectName.isNotEmpty){
                      final project = Project(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          name: projectName
                      );
                      Provider.of<TimeEntryProvider>(context, listen: false).addProject(project);
                    }
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Project added succefully"))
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