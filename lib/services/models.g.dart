// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Goal _$GoalFromJson(Map<String, dynamic> json) => Goal(
  name: json['name'] as String? ?? "",
  type: json['type'] as String? ?? "",
  targetReps: json['targetReps'] as num? ?? 0,
  unit: json['unit'] as String? ?? "",
  days:
      (json['days'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
);

Map<String, dynamic> _$GoalToJson(Goal instance) => <String, dynamic>{
  'name': instance.name,
  'type': instance.type,
  'targetReps': instance.targetReps,
  'unit': instance.unit,
  'days': instance.days,
};

Log _$LogFromJson(Map<String, dynamic> json) => Log(
  goal: json['goal'] as String? ?? "",
  reps: json['reps'] as num? ?? 0,
  timestamp: Log._dtFromMillis((json['timestamp'] as num).toInt()),
);

Map<String, dynamic> _$LogToJson(Log instance) => <String, dynamic>{
  'goal': instance.goal,
  'reps': instance.reps,
  'timestamp': Log._dtToMillis(instance.timestamp),
};

UserData _$UserDataFromJson(Map<String, dynamic> json) => UserData(
  goals:
      (json['goals'] as List<dynamic>?)
          ?.map((e) => Goal.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  logs:
      (json['logs'] as List<dynamic>?)
          ?.map((e) => Log.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$UserDataToJson(UserData instance) => <String, dynamic>{
  'goals': instance.goals,
  'logs': instance.logs,
};
