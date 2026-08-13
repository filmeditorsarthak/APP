import 'package:cinexa/models/project_model.dart';
import 'package:cinexa/models/user_model.dart';
import 'package:cinexa/services/project_service.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:cinexa/utils/validators.dart';
import 'package:cinexa/widgets/app_text_field.dart';
import 'package:cinexa/widgets/primary_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({super.key, this.client, this.project});

  final UserModel? client;
  final ProjectModel? project;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _projectService = ProjectService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedClientId = '';
  String _selectedStatus = 'In Progress';
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.project != null;
    if (_isEditing) {
      _titleController.text = widget.project!.title;
      _descriptionController.text = widget.project!.description;
      _selectedStatus = widget.project!.status;
      _selectedClientId = widget.project!.clientId;
    } else {
      _selectedClientId = widget.client?.id ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClientId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final clientDoc = await _firestore.collection('users').doc(_selectedClientId).get();
      final clientName = (clientDoc.data()?['name'] ?? '').toString();

      if (_isEditing) {
        await _projectService.updateStatus(widget.project!.id, _selectedStatus);
        await _firestore.collection('projects').doc(widget.project!.id).update({
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'clientId': _selectedClientId,
          'clientName': clientName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await _projectService.createProject(
          clientId: _selectedClientId,
          clientName: clientName,
          title: _titleController.text,
          description: _descriptionController.text,
          status: _selectedStatus,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditing ? 'Project updated.' : 'Project created.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit project' : 'New project'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _firestore.collection('users').where('role', isEqualTo: 'client').snapshots(),
                  builder: (context, snapshot) {
                    final users = snapshot.data?.docs ?? const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                    final items = users.map((doc) => UserModel.fromFirestore(doc)).toList();
                    if (items.isEmpty) {
                      return const Text('No clients available');
                    }
                    return DropdownButtonFormField<String>(
                      initialValue: _selectedClientId.isNotEmpty ? _selectedClientId : items.first.id,
                      items: items
                          .map((user) => DropdownMenuItem<String>(
                                value: user.id,
                                child: Text(user.name),
                              ))
                          .toList(),
                      onChanged: (value) => setState(() => _selectedClientId = value ?? ''),
                      decoration: const InputDecoration(labelText: 'Client'),
                    );
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Title',
                  controller: _titleController,
                  hintText: 'Project title',
                  validator: (value) => Validators.validateRequired(value, fieldName: 'Title'),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Description',
                  controller: _descriptionController,
                  hintText: 'Project description',
                  maxLines: 5,
                  validator: (value) => Validators.validateRequired(value, fieldName: 'Description'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  items: const [
                    DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                    DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                    DropdownMenuItem(value: 'On Hold', child: Text('On Hold')),
                  ],
                  onChanged: (value) => setState(() => _selectedStatus = value ?? 'In Progress'),
                  decoration: const InputDecoration(labelText: 'Status'),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: _isEditing ? 'Update project' : 'Create project',
                  isLoading: _isLoading,
                  onPressed: _save,
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Confirm status change'),
                          content: Text('Update status to $_selectedStatus?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm')),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await _projectService.updateStatus(widget.project!.id, _selectedStatus);
                        if (mounted) Navigator.pop(context);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: const Text('Confirm status change'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
