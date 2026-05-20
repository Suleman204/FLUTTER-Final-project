class Workout {
  final String id;
  final String userId;
  final String workoutName;
  final int caloriesBurned;
  final int duration;
  final DateTime createdAt;

  Workout({
    required this.id,
    required this.userId,
    required this.workoutName,
    required this.caloriesBurned,
    required this.duration,
    required this.createdAt,
  });

  factory Workout.fromJson(
    Map<String, dynamic> json,
  ) {
    return Workout(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      workoutName:
          json['workout_name'] as String? ??
          'General Workout',
      caloriesBurned:
          json['calories_burned'] as int? ?? 0,
      duration: json['duration'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(
              json['created_at'] as String,
            )
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'workout_name': workoutName,
      'calories_burned': caloriesBurned,
      'duration': duration,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Workout copyWith({
    String? id,
    String? userId,
    String? workoutName,
    int? caloriesBurned,
    int? duration,
    DateTime? createdAt,
  }) {
    return Workout(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      workoutName:
          workoutName ?? this.workoutName,
      caloriesBurned:
          caloriesBurned ??
          this.caloriesBurned,
      duration: duration ?? this.duration,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}