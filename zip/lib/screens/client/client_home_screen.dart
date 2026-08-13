import 'package:cinexa/models/project_model.dart';
import 'package:cinexa/providers/auth_provider.dart';
import 'package:cinexa/screens/client/project_detail_screen.dart';
import 'package:cinexa/services/project_service.dart';
import 'package:cinexa/widgets/empty_state.dart';
import 'package:cinexa/widgets/loading_skeleton.dart';
import 'package:cinexa/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final ProjectService _projectService = ProjectService();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: StreamBuilder<List<ProjectModel>>(
          stream: _projectService.getClientProjects(user.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            }
            if (snapshot.hasError) {
              return _buildErrorState();
            }

            final projects = snapshot.data ?? const <ProjectModel>[];

            if (projects.isEmpty) {
              return const EmptyState(
                title: 'No projects yet',
                message: 'Your studio projects will appear here as soon as they are created.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return ProjectCard(
                  project: project,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: project)),
                    );
                  },
                );
              },
            );
          },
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
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: SizedBox(
              height: 120,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LoadingSkeleton(height: 20, width: 180),
                      SizedBox(height: 12),
                      LoadingSkeleton(height: 14, width: 260),
                      SizedBox(height: 10),
                      LoadingSkeleton(height: 14, width: 220),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return const EmptyState(
      title: 'Unable to load projects',
      message: 'Please pull to refresh or try again shortly.',
      icon: Icons.error_outline,
    );
  }
}
