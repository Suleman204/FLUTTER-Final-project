import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/workout.dart';
import '../models/water_log.dart';

class FitnessRepository {
  sb.SupabaseClient get _client => SupabaseService.client;

  Future<List<Workout>> getWorkouts() async {
    try {
      final user = SupabaseService.currentUser;

      if (user == null) {
        throw Exception("User session unavailable.");
      }

      final response = await _client
          .from('workouts')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final List<dynamic> list = response as List<dynamic>;

      final workouts = list
          .map(
            (w) => Workout.fromJson(
              w as Map<String, dynamic>,
            ),
          )
          .toList();

      await HiveService.saveWorkouts(
        workouts.map((w) => w.toJson()).toList(),
      );

      return workouts;
    } catch (e) {
      final cached = HiveService.getWorkouts();

      return cached
          .map((e) => Workout.fromJson(e))
          .toList();
    }
  }

  Future<Workout> logWorkout(
    Workout workout,
  ) async {
    try {
      final response = await _client
          .from('workouts')
          .insert(workout.toJson())
          .select()
          .single();

      final created = Workout.fromJson(response);

      final List<Workout> current =
          await getWorkouts();

      current.insert(0, created);

      await HiveService.saveWorkouts(
        current.map((w) => w.toJson()).toList(),
      );

      return created;
    } catch (e) {
      final List<Workout> current =
          await getWorkouts();

      current.insert(0, workout);

      await HiveService.saveWorkouts(
        current.map((w) => w.toJson()).toList(),
      );

      await HiveService.queuePendingSync(
        'add_workout',
        workout.toJson(),
      );

      return workout;
    }
  }

  Future<List<WaterLog>> getWaterLogs() async {
    try {
      final user = SupabaseService.currentUser;

      if (user == null) {
        throw Exception("User session unavailable.");
      }

      final todayStart =
          '${DateTime.now().toIso8601String().substring(0, 10)}T00:00:00';

      final response = await _client
          .from('water_logs')
          .select()
          .eq('user_id', user.id)
          .gte('created_at', todayStart)
          .order('created_at', ascending: false);

      final List<dynamic> list =
          response as List<dynamic>;

      final logs = list
          .map(
            (l) => WaterLog.fromJson(
              l as Map<String, dynamic>,
            ),
          )
          .toList();

      await HiveService.saveWaterLogs(
        logs.map((l) => l.toJson()).toList(),
      );

      return logs;
    } catch (e) {
      final cached = HiveService.getWaterLogs();

      return cached
          .map((e) => WaterLog.fromJson(e))
          .toList();
    }
  }

  Future<WaterLog> logWater(
    WaterLog waterLog,
  ) async {
    try {
      final response = await _client
          .from('water_logs')
          .insert(waterLog.toJson())
          .select()
          .single();

      final created = WaterLog.fromJson(response);

      final List<WaterLog> current =
          await getWaterLogs();

      current.insert(0, created);

      await HiveService.saveWaterLogs(
        current.map((l) => l.toJson()).toList(),
      );

      return created;
    } catch (e) {
      final List<WaterLog> current =
          await getWaterLogs();

      current.insert(0, waterLog);

      await HiveService.saveWaterLogs(
        current.map((l) => l.toJson()).toList(),
      );

      await HiveService.queuePendingSync(
        'add_water',
        waterLog.toJson(),
      );

      return waterLog;
    }
  }

  Future<void> syncOfflinePendingChanges() async {
    final queue =
        HiveService.getPendingSyncQueue();

    if (queue.isEmpty) {
      return;
    }

    for (final item in queue) {
      final String action = item['action'];

      final Map<String, dynamic> payload =
          Map<String, dynamic>.from(
        item['payload'],
      );

      try {
        if (action == 'add_workout') {
          await _client
              .from('workouts')
              .insert(payload);
        } else if (action == 'add_water') {
          await _client
              .from('water_logs')
              .insert(payload);
        }
      } catch (e) {
        return;
      }
    }

    await HiveService.clearPendingSyncQueue();
  }
}