import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:time_tracker/models/project_model.dart';
import 'package:time_tracker/models/task_model.dart';
import 'package:time_tracker/models/time_entry_model.dart';

class TimeEntryProvider with ChangeNotifier{
  final LocalStorage storage;
  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<TimeEntry> get times => _entries;
  List<Project> get projects => _projects;
  List<Task> get tasks => _tasks;

  TimeEntryProvider(this.storage){
    _loadStorage();
    notifyListeners();
  }

  void _loadStorage(){
    final storageEntry = storage.getItem('entries');
    if(storageEntry != null){
      List<dynamic> decodeEntryStorage = jsonDecode(storageEntry);
      _entries = decodeEntryStorage.map((time) => TimeEntry.fromJson(time)).toList();
    }
    final storageProject = storage.getItem('projects');
    if(storageProject != null){
      List<dynamic> decodeProjectStorage = jsonDecode(storageProject);
      _projects = decodeProjectStorage.map((time) => Project.fromJson(time)).toList();
    }
    final storageTask = storage.getItem('tasks');
    if(storageTask != null){
      List<dynamic> decodeTaskStorage = jsonDecode(storageTask);
      _tasks = decodeTaskStorage.map((time) => Task.fromJson(time)).toList();
    }
  }
  void _saveStorage(){
    storage.setItem('entries', jsonEncode(_entries.map((time) => time).toList()));
    storage.setItem('projects', jsonEncode(_projects.map((project) => project).toList()));
    storage.setItem('tasks', jsonEncode(_tasks.map((task) => task).toList()));
  }

  //ADD TIME ENTRY
  void addTimeEntry(TimeEntry entry){
    _entries.add(entry);
    _saveStorage();
    notifyListeners();
  }
  //REMOVE TIME ENTRY
  void removeTimeEntry(String id){
    _entries.removeWhere((entry) => entry.id == id);
    _saveStorage();
    notifyListeners();
  }

  //ADD PROJECT
  void addProject(Project project){
    _projects.add(project);
    _saveStorage();
    notifyListeners();
  }
  //REMOVE PROJECT
  void removeProject(String id){
    _projects.removeWhere((project) => project.id == id);
    _saveStorage();
    notifyListeners();
  }

  //ADD TASK
  void addTask(Task task){
    _tasks.add(task);
    _saveStorage();
    notifyListeners();
  }
  //REMOVE TASK
  void removeTask(String id){
    _tasks.removeWhere((task) => task.id == id);
    _saveStorage();
    notifyListeners();
  }

}