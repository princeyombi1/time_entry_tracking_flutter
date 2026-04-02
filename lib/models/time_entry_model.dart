class TimeEntry{
  final String id, projectId, taskId, note;
  final int totalTime;
  final DateTime date;
    TimeEntry({
      required this.id,
      required this.projectId,
      required this.taskId,
      required this.date,
      required this.totalTime,
      required this.note,
  });

    factory TimeEntry.fromJson(Map<String, dynamic> json){
      return TimeEntry(
          id: json['id'],
          projectId: json['projectId'],
          taskId: json['taskId'],
          date: DateTime.parse(json['date']),
          totalTime: json['totalTime'],
          note: json['note']
      );
    }

    Map<String, dynamic> toJson(){
      return {
        'id': id,
        'projectId': projectId,
        'taskId': taskId,
        'date': date.toLocal().toString(),
        'totalTime': totalTime,
        'note': note
      };
    }

    @override
    String toString(){
      return "[${date}, ${totalTime}, ${note}]";
    }
}