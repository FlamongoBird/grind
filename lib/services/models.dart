import 'package:json_annotation/json_annotation.dart';
part 'models.g.dart';

@JsonSerializable()
class Goal {
  String name;
  String type;
  num targetReps;
  String unit;
  List<int> days;

  Goal({
    this.name = "",
    this.type = "",
    this.targetReps = 0,
    this.unit = "",
    this.days = const [],
  });

  factory Goal.fromJson(Map<String, dynamic> json) => _$GoalFromJson(json);
  Map<String, dynamic> toJson() => _$GoalToJson(this);
}

@JsonSerializable()
class Log {
  String goal;
  num reps;
  @JsonKey(name: 'timestamp', fromJson: _dtFromMillis, toJson: _dtToMillis)
  DateTime timestamp;

  Log({this.goal = "", this.reps = 0, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.fromMicrosecondsSinceEpoch(0);

  factory Log.fromJson(Map<String, dynamic> json) => _$LogFromJson(json);
  Map<String, dynamic> toJson() => _$LogToJson(this);

  static DateTime _dtFromMillis(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms);
  static int _dtToMillis(DateTime dt) => dt.millisecondsSinceEpoch;
}

@JsonSerializable()
class UserData {
  List<Goal> goals;
  List<Log> logs;

  /// etc...

  UserData({this.goals = const [], this.logs = const []});

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);
  Map<String, dynamic> toJson() => _$UserDataToJson(this);
}
