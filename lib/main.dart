import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:time_tracker/provider/time_entry_provider.dart';
import 'package:time_tracker/screens/add_entry_screen.dart';
import 'package:time_tracker/screens/add_project_screen.dart';
import 'package:time_tracker/screens/add_task_screen.dart';
import 'package:time_tracker/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:localstorage/localstorage.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await initLocalStorage();
  await initializeDateFormatting('fr_FR', null);
  runApp(
      MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => TimeEntryProvider(localStorage))
          ],
          child: MyApp(),
      )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      routes: {
        '/' : (context) => MyHomePage(title: 'Time Tracking'),
        '/projects' : (context) => AddProjectScreen(),
        '/tasks' : (context) => AddTaskScreen(),
        '/entries' : (context) => AddEntryScreen(),
      },
    );
  }
}

