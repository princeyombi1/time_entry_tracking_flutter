import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/project_model.dart';
import 'package:time_tracker/models/task_model.dart';
import 'package:time_tracker/models/time_entry_model.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? project;
  String? task;
  DateTime date = DateTime.now();
  final TextEditingController totalTimeController = TextEditingController();
  final TextEditingController noteController = TextEditingController();



  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          drawer: Drawer(
            child: Column(
              children: [
                Container(
                  color: Colors.teal,
                  child: DrawerHeader(
                      child: Center(child: Text("Menu", style: TextStyle(color: Colors.white),),)
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.folder),
                  title: Text('Projects'),
                  onTap: (){
                    Navigator.pushNamed(context, '/projects');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.task),
                  title: Text('Tasks'),
                  onTap: (){
                    Navigator.pushNamed(context, '/tasks');
                  },
                ),
              ],
            ),
          ),
          appBar: AppBar(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            title: Center(child: Text(widget.title),),
            bottom: TabBar(
                labelColor: Colors.white,
                labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                indicatorColor: Colors.amber,
                tabs: [
                  Tab(text: "All Entries",),
                  Tab(text: "Grouped by Projects",),
                ]
            ),
          ),
          body: TabBarView(
              children: [
                Consumer<TimeEntryProvider>(
                    builder: (context, provider, child){
                      final entries = provider.times;
                      if (entries.isEmpty) {
                        return const Center(child: Text("No entries yet. Tap + to add one!"));
                      }
                      final projects = provider.projects;
                      final tasks = provider.tasks;
                      return ListView.builder(
                        itemCount: entries.length,
                          itemBuilder: (context, index){
                            final entry = entries[index];
                            String formatDate = DateFormat('d MMMM y').format(entry.date);
                            final projectName = provider.projects
                                .firstWhere((p) => p.id == entry.projectId,
                                orElse: () => Project(id: '', name: "Unknown Project")) // Fallback
                                .name;

                            final taskName = provider.tasks
                                .firstWhere((t) => t.id == entry.taskId,
                                orElse: () => Task(id:'', name: "Deleted Task")) // Fallback
                                .name;
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.teal.shade100,
                                  child: Text(projectName.split(' ')[1][0]), // Show first letter
                                ),
                                title: Text(
                                  '$taskName - ${entry.totalTime}h',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (entry.note.isNotEmpty) Text(entry.note),
                                    Text(
                                      formatDate,
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () {
                                    // Call your provider to delete the entry
                                    provider.removeTimeEntry(entry.id);
                                  },
                                ),
                              ),
                            );
                          }
                      );
                    }
                ),
                Consumer<TimeEntryProvider>(
                    builder: (context, provider, child){
                      Map<String, List<TimeEntry>> groupedEntries = {};
                      final allEntries = provider.times;
                      final projects = provider.projects;
                      for(var project in projects){
                        List<TimeEntry> list = allEntries
                            .where((entry) => entry.projectId == project.id).toList();
                        if(list.isNotEmpty){
                          groupedEntries[project.name] = list;
                        }
                      }
                      final projectsNames = groupedEntries.keys.toList();

                      //Préparation des données pour le graphique
                      List<PieChartSectionData> chartSections = groupedEntries.entries.map((entry){
                        double totalHours = entry.value.fold(0.0, (sum, item)=> sum + item.totalTime);
                        return PieChartSectionData(
                          value: totalHours,
                          title: '${entry.key}\n ${totalHours}h',
                          color: Colors.teal.withOpacity(0.6),
                          radius: 50,
                        );
                      }).toList();

                      return Column(
                        children: [
                          SizedBox(height: 20,),
                          // --- ZONE GRAPHIQUE ---
                          if(allEntries.isNotEmpty)
                            SizedBox(
                              height: 300,
                              child: PieChart(PieChartData(sections: chartSections)),
                            ),
                          SizedBox(height: 20,),
                          // --- ZONE LISTE ---
                          Expanded(
                              child: ListView.builder(
                                  itemCount: projectsNames.length,
                                  itemBuilder: (context, index){
                                    final projectName = projectsNames[index];
                                    final entries = groupedEntries[projectName] ?? [];
                                    return Column(
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: Text(projectName),
                                        ),
                                        ...entries.map((entry){
                                          final taskName = provider.tasks
                                              .firstWhere((t) => t.id == entry.taskId,
                                              orElse: () => Task(id:'', name: "Unknown Task"))
                                              .name;
                                          return Card(
                                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                            child: ListTile(
                                              title: Text(
                                                '$taskName - ${entry.totalTime}h',
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                              subtitle: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (entry.note.isNotEmpty) Text(entry.note),
                                                  Text(
                                                    entry.date.toLocal().toString().split(' ')[0],
                                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                                  ),
                                                ],
                                              ),
                                              trailing: IconButton(
                                                icon: const Icon(Icons.delete, color: Colors.redAccent),
                                                onPressed: () {
                                                  // Call your provider to delete the entry
                                                  provider.removeTimeEntry(entry.id);
                                                },
                                              ),
                                            ),
                                          );
                                        })
                                      ],
                                    );
                                  }
                              )
                          )
                        ],
                      );


                    }
                ),
              ]
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.amber,
              onPressed: (){
                Navigator.pushNamed(context, '/entries');
              },
            child: Icon(Icons.add, color: Colors.white,),
          ),
        )
    );
  }
}