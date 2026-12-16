import '../../domain/entities/activity_entity.dart';
import '../../domain/repositories/activity_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/simulated_datasource.dart';
import '../models/activity_model.dart';

class ActivityRepositoryImpl implements ActivityRepository {
  final FirestoreDataSource _firestoreDataSource;
  final SimulatedDataSource _simulatedDataSource = SimulatedDataSource.instance;

  ActivityRepositoryImpl(this._firestoreDataSource);

  @override
  Stream<List<ActivityEntity>> watchActivities(String ownerId) {
    if (_firestoreDataSource.isAvailable) {
      return _firestoreDataSource.watchActivities(ownerId);
    }
    return _simulatedDataSource.watchActivities(ownerId);
  }

  @override
  Future<List<ActivityEntity>> getActivities(String ownerId) async {
    if (_firestoreDataSource.isAvailable) {
      final list = await _firestoreDataSource.getActivities(ownerId);
      if (list.isNotEmpty) return list;
    }
    return _simulatedDataSource.getActivities(ownerId);
  }

  @override
  Future<void> logActivity(ActivityEntity activity) async {
    final model = ActivityModel.fromEntity(activity);
    await _simulatedDataSource.logActivity(model);
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.saveActivity(model);
    }
  }
}
