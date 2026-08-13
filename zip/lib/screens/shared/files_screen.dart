import 'dart:io';

import 'package:cinexa/models/file_model.dart';
import 'package:cinexa/providers/auth_provider.dart';
import 'package:cinexa/services/file_service.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:cinexa/widgets/empty_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class FilesScreen extends StatefulWidget {
  const FilesScreen({super.key});

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  final FileService _fileService = FileService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _projectId = '';
  double _progress = 0;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _loadLatestProject();
  }

  Future<void> _loadLatestProject() async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final snapshot = await _firestore.collection('projects').orderBy('updatedAt', descending: true).limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      setState(() => _projectId = snapshot.docs.first.id);
    }
  }

  Future<void> _uploadFile() async {
    final selected = await _fileService.pickFile();
    if (selected == null || _projectId.isEmpty) return;

    final file = File(selected.path!);
    setState(() => _uploading = true);

    try {
      await _fileService.uploadFile(
        projectId: _projectId,
        fileName: selected.name,
        file: file,
        onProgress: (progress) => setState(() => _progress = progress),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File uploaded successfully.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      setState(() {
        _uploading = false;
        _progress = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Files'),
        actions: [
          if (user.role == 'admin')
            IconButton(
              onPressed: _uploadFile,
              icon: const Icon(Icons.upload_file),
            ),
        ],
      ),
      body: _projectId.isEmpty
          ? const EmptyState(title: 'No project available', message: 'Files will appear once a project exists.')
          : StreamBuilder<List<FileModel>>(
              stream: _fileService.getProjectFiles(_projectId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const EmptyState(title: 'Unable to load files', message: 'Try again later.', icon: Icons.error_outline);
                }

                final files = snapshot.data ?? const <FileModel>[];

                if (_uploading) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: AppColors.accent),
                          const SizedBox(height: 16),
                          const Text('Uploading file...'),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(value: _progress, color: AppColors.accent),
                        ],
                      ),
                    ),
                  );
                }

                if (files.isEmpty) {
                  return const EmptyState(
                    title: 'No files uploaded',
                    message: 'Use the upload button to add project assets or references.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: files.length,
                  itemBuilder: (context, index) {
                    final file = files[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          _fileIcon(file.type),
                          color: AppColors.accent,
                        ),
                        title: Text(file.name),
                        subtitle: Text(
                          '${_formatFileSize(file.size)} • ${DateFormat('MMM d, y').format(file.uploadedAt)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () async {
                                final uri = Uri.parse(file.url);
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                                }
                              },
                              icon: const Icon(Icons.download),
                            ),
                            if (user.role == 'admin')
                              IconButton(
                                onPressed: () async {
                                  await _fileService.deleteFile(_projectId, file.id, file.url);
                                },
                                icon: const Icon(Icons.delete_outline),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  IconData _fileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
        return Icons.image;
      case 'doc':
      case 'docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }
}
