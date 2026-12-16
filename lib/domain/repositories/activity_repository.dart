import '../entities/activity_entity.dart';

abstract class ActivityRepository {
  Stream<List<ActivityEntity>> watchActivities(String ownerId);
  Future<List<ActivityEntity>> getActivities(String ownerId);
  Future<void> logActivity(ActivityEntity activity);
}
