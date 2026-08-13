import 'package:cinexa/models/project_model.dart';
import 'package:cinexa/models/user_model.dart';
import 'package:cinexa/screens/admin/client_detail_screen.dart';
import 'package:cinexa/screens/admin/project_form_screen.dart';
import 'package:cinexa/services/project_service.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:cinexa/widgets/empty_state.dart';
import 'package:cinexa/widgets/loading_skeleton.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ProjectService _projectService = ProjectService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProjectFormScreen()),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search clients or projects',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestore.collection('users').where('role', isEqualTo: 'client').snapshots(),
                builder: (context, usersSnap) {
                  if (usersSnap.connectionState == ConnectionState.waiting) {
                    return _buildLoadingState();
                  }
                  if (usersSnap.hasError) {
                    return _buildErrorState();
                  }

                  final users = usersSnap.data?.docs.map((doc) => UserModel.fromFirestore(doc)).toList() ?? <UserModel>[];
                  final filteredUsers = users.where((user) {
                    final q = _query.trim().toLowerCase();
                    if (q.isEmpty) return true;
                    return user.name.toLowerCase().contains(q) || user.email.toLowerCase().contains(q);
                  }).toList();

                  if (filteredUsers.isEmpty) {
                    return const EmptyState(
                      title: 'No clients found',
                      message: 'Clients will appear here once they sign up.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return FutureBuilder<List<ProjectModel>>(
                        future: _projectService.getClientProjects(user.id).first,
                        builder: (context, snapshot) {
                          final projects = snapshot.data ?? const <ProjectModel>[];
                          final completed = projects.where((p) => p.status.toLowerCase() == 'completed').length;
                          final inProgress = projects.where((p) => p.status.toLowerCase() == 'in progress').length;
                          final onHold = projects.where((p) => p.status.toLowerCase() == 'on hold').length;

                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.accent,
                                child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'C'),
                              ),
                              title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(user.email),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _MetricChip(label: 'Projects', value: '${projects.length}'),
                                      const SizedBox(width: 8),
                                      _MetricChip(label: 'Done', value: '$completed'),
                                      const SizedBox(width: 8),
                                      _MetricChip(label: 'Active', value: '$inProgress'),
                                    ],
                                  ),
                                  if (onHold > 0) ...[
                                    const SizedBox(height: 8),
                                    Text('On hold: $onHold', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                  ],
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ClientDetailScreen(client: user),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(
          5,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      LoadingSkeleton(width: 48, height: 48),
                      SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LoadingSkeleton(height: 18),
                          SizedBox(height: 8),
                          LoadingSkeleton(height: 14),
                        ],
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return const EmptyState(
      title: 'Something went wrong',
      message: 'Try refreshing the dashboard.',
      icon: Icons.error_outline,
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label $value',
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
    );
  }
}
