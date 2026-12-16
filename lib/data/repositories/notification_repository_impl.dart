import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/simulated_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final FirestoreDataSource _firestoreDataSource;
  final SimulatedDataSource _simulatedDataSource = SimulatedDataSource.instance;

  NotificationRepositoryImpl(this._firestoreDataSource);

  @override
  Stream<List<NotificationEntity>> watchNotifications(String userId) {
    if (_firestoreDataSource.isAvailable) {
      return _firestoreDataSource.watchNotifications(userId);
    }
    return _simulatedDataSource.watchNotifications(userId);
  }

  @override
  Future<List<NotificationEntity>> getNotifications(String userId) async {
    return _simulatedDataSource.getNotifications(userId);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _simulatedDataSource.markAsRead(notificationId);
    if (_firestoreDataSource.isAvailable) {
      await _firestoreDataSource.markNotificationRead(notificationId);
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await _simulatedDataSource.markAllAsRead(userId);
  }
}
