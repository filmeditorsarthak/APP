import 'dart:io';

import 'package:cinexa/models/file_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FileService {
  FileService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  Future<PlatformFile?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) {
      return null;
    }
    return result.files.first;
  }

  Future<FileModel> uploadFile({
    required String projectId,
    required String fileName,
    required File file,
    required void Function(double progress) onProgress,
  }) async {
    final fileExt = file.path.split('.').last;
    final storageRef = _storage.ref().child('projects/$projectId/files/${DateTime.now().millisecondsSinceEpoch}.$fileExt');
    final uploadTask = storageRef.putFile(file);

    uploadTask.snapshotEvents.listen((snapshot) {
      final progress = snapshot.bytesTransferred / snapshot.totalBytes;
      onProgress(progress);
    });

    final snapshot = await uploadTask.whenComplete(() => null);
    final downloadUrl = await snapshot.ref.getDownloadURL();

    final doc = {
      'name': fileName,
      'url': downloadUrl,
      'size': file.lengthSync(),
      'type': fileExt,
      'uploadedAt': FieldValue.serverTimestamp(),
    };

    final ref = _firestore.collection('projects').doc(projectId).collection('files').doc();
    await ref.set(doc);

    final savedDoc = await ref.get();
    return FileModel.fromFirestore(savedDoc);
  }

  Stream<List<FileModel>> getProjectFiles(String projectId) {
    return _firestore
        .collection('projects')
        .doc(projectId)
        .collection('files')
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(FileModel.fromFirestore).toList());
  }

  Future<void> deleteFile(String projectId, String fileId, String url) async {
    try {
      await _firestore.collection('projects').doc(projectId).collection('files').doc(fileId).delete();
      try {
        await _storage.refFromURL(url).delete();
      } catch (_) {}
    } catch (e) {
      throw Exception('Unable to delete file: $e');
    }
  }
}
