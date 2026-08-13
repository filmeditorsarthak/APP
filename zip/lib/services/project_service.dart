import 'package:cinexa/models/project_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectService {
  ProjectService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _projectsRef =>
      _firestore.collection('projects');

  Future<void> createProject({
    required String clientId,
    required String clientName,
    required String title,
    required String description,
    required String status,
  }) async {
    try {
      final project = {
        'clientId': clientId,
        'clientName': clientName,
        'title': title.trim(),
        'description': description.trim(),
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _projectsRef.add(project);
    } catch (e) {
      throw Exception('Unable to create project: $e');
    }
  }

  Future<void> updateStatus(String projectId, String status) async {
    try {
      await _projectsRef.doc(projectId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Unable to update project status: $e');
    }
  }

  Stream<List<ProjectModel>> getClientProjects(String clientId) {
    return _projectsRef
        .where('clientId', isEqualTo: clientId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ProjectModel.fromFirestore).toList());
  }

  Stream<List<ProjectModel>> getAllProjectsWithClients() {
    return _projectsRef
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ProjectModel.fromFirestore).toList());
  }

  Future<void> deleteProject(String projectId) async {
    try {
      await _projectsRef.doc(projectId).delete();
    } catch (e) {
      throw Exception('Unable to delete project: $e');
    }
  }
}
