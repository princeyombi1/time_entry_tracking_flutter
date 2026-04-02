import 'dart:io';

import 'package:csv/csv.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:time_tracker/models/project_model.dart';
import 'package:time_tracker/models/task_model.dart';
import 'package:time_tracker/models/time_entry_model.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';

//EXPORT ENTRIES TO CSV
Future<void> exportEntriesToCsv(List<TimeEntry> entries, List<Project> projects) async{
  // 1. Préparer les données (En-tête + Lignes)
  List<List<dynamic>> rows = [];
  rows.add(["Date", "Projet", "Durée (h)", "Note"]); // Colonnes Excel

  for(var entry in entries){
    final projectName = projects
        .firstWhere((t)=> t.id == entry.projectId).name;

    List<dynamic> row = [];
    row.add(entry.date.toIso8601String().split('T')[0]);
    row.add(projectName);
    row.add(entry.totalTime);
    row.add(entry.note);
    rows.add(row);
  }
  // 2. Convertir en chaîne de caractères CSV
  String csvData = ListToCsvConverter().convert(rows);
  // 3. Obtenir le dossier temporaire et enregistrer
  final directory = await getTemporaryDirectory();
  final path = "${directory.path}/export_temps.csv";
  final file = File(path);
  await file.writeAsString(csvData);
  // 4. Partager le fichier (pour que l'utilisateur puisse se l'envoyer)
  await Share.shareXFiles([XFile(path)], text: 'Mon rapport de temps');
  print('Fichier exporté');
}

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
                // Dans ton Drawer, sous tes ListTile existants :
                ListTile(
                  leading: const Icon(Icons.download, color: Colors.teal),
                  title: const Text('Exporter en CSV'),
                  onTap: () async {
                    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
                    await exportEntriesToCsv(provider.times, provider.projects);
                    Navigator.pop(context); // Fermer le menu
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
                            final DateFormat formatter = DateFormat.yMMMMd('fr_FR');
                            String formatDate = formatter.format(entry.date);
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
                              child: PieChart(
                                  PieChartData(
                                      sections: chartSections,
                                    sectionsSpace: 2
                                  )
                              ),
                            ),
                          SizedBox(height: 20,),
                          Divider(height: 30),
                          // --- ZONE LISTE ---
                          Expanded(
                              child: ListView.builder(
                                  itemCount: projectsNames.length,
                                  itemBuilder: (context, index){
                                    final projectName = projectsNames[index];
                                    final entries = groupedEntries[projectName] ?? [];

                                    return ExpansionTile( // Utilisation d'un menu déroulant pour plus de clarté
                                      title: Text(projectName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      subtitle: Text("${entries.length} entrées"),
                                      children: entries.map((entry) {
                                        final taskName = provider.tasks
                                            .firstWhere((t) => t.id == entry.taskId,
                                            orElse: () => Task(id:'', name: "Tâche supprimée"))
                                            .name;

                                        return ListTile(
                                          title: Text("$taskName - ${entry.totalTime}h"),
                                          subtitle: Text(DateFormat('d MMMM y').format(entry.date)),
                                          trailing: IconButton(
                                            icon: const Icon(Icons.delete, size: 20, color: Colors.red,),
                                            onPressed: () => provider.removeTimeEntry(entry.id),
                                          ),
                                        );
                                      }).toList(),
                                    );

                                    /* AFFICHE EN CARD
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
                                                  provider.removeTimeEntry(entry.id);
                                                },
                                              ),
                                            ),
                                          );
                                        })
                                      ],
                                    );

                                     */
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