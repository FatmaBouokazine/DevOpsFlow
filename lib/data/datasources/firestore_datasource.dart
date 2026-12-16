import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/firebase_service.dart';
import '../models/user_model.dart';
import '../models/project_model.dart';
import '../models/pipeline_model.dart';
import '../models/deployment_model.dart';
import '../models/activity_model.dart';
import '../models/notification_model.dart';

class FirestoreDataSource {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  bool get isAvailable => FirebaseService.isInitialized;

  // Users
  Future<void> saveUser(UserModel user) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.id)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Future<UserModel?> getUser(String userId) async {
    if (!isAvailable) return null;
    final doc = await _firestore.collection(AppConstants.usersCollection).doc(userId).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  // Projects
  Stream<List<ProjectModel>> watchProjects(String ownerId) {
    if (!isAvailable) return Stream.value([]);
    return _firestore
        .collection(AppConstants.projectsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProjectModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<ProjectModel>> getProjects(String ownerId) async {
    if (!isAvailable) return [];
    final snapshot = await _firestore
        .collection(AppConstants.projectsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .get();
    return snapshot.docs
        .map((doc) => ProjectModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> saveProject(ProjectModel project) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.projectsCollection)
        .doc(project.id)
        .set(project.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteProject(String projectId) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.projectsCollection)
        .doc(projectId)
        .delete();
  }

  // Pipelines
  Stream<List<PipelineModel>> watchPipelines(String ownerId) {
    if (!isAvailable) return Stream.value([]);
    return _firestore
        .collection(AppConstants.pipelinesCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PipelineModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<PipelineModel>> getPipelines(String ownerId) async {
    if (!isAvailable) return [];
    final snapshot = await _firestore
        .collection(AppConstants.pipelinesCollection)
        .where('ownerId', isEqualTo: ownerId)
        .get();
    return snapshot.docs
        .map((doc) => PipelineModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> savePipeline(PipelineModel pipeline) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.pipelinesCollection)
        .doc(pipeline.id)
        .set(pipeline.toMap(), SetOptions(merge: true));
  }

  // Deployments
  Stream<List<DeploymentModel>> watchDeployments(String ownerId) {
    if (!isAvailable) return Stream.value([]);
    return _firestore
        .collection(AppConstants.deploymentsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DeploymentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<DeploymentModel>> getDeployments(String ownerId) async {
    if (!isAvailable) return [];
    final snapshot = await _firestore
        .collection(AppConstants.deploymentsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .get();
    return snapshot.docs
        .map((doc) => DeploymentModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> saveDeployment(DeploymentModel deployment) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.deploymentsCollection)
        .doc(deployment.id)
        .set(deployment.toMap(), SetOptions(merge: true));
  }

  // Activities
  Stream<List<ActivityModel>> watchActivities(String ownerId) {
    if (!isAvailable) return Stream.value([]);
    return _firestore
        .collection(AppConstants.activitiesCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ActivityModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<ActivityModel>> getActivities(String ownerId) async {
    if (!isAvailable) return [];
    final snapshot = await _firestore
        .collection(AppConstants.activitiesCollection)
        .where('ownerId', isEqualTo: ownerId)
        .get();
    return snapshot.docs
        .map((doc) => ActivityModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> saveActivity(ActivityModel activity) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.activitiesCollection)
        .doc(activity.id)
        .set(activity.toMap(), SetOptions(merge: true));
  }

  // Notifications
  Stream<List<NotificationModel>> watchNotifications(String userId) {
    if (!isAvailable) return Stream.value([]);
    return _firestore
        .collection(AppConstants.notificationsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> markNotificationRead(String notificationId) async {
    if (!isAvailable) return;
    await _firestore
        .collection(AppConstants.notificationsCollection)
        .doc(notificationId)
        .update({'isRead': true});
  }
}
