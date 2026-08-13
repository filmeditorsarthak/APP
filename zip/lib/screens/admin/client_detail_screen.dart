import 'package:cinexa/models/project_model.dart';
import 'package:cinexa/models/user_model.dart';
import 'package:cinexa/screens/admin/project_form_screen.dart';
import 'package:cinexa/services/project_service.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:cinexa/widgets/project_card.dart';
import 'package:flutter/material.dart';

class ClientDetailScreen extends StatelessWidget {
  ClientDetailScreen({super.key, required this.client});

  final UserModel client;
  final ProjectService _projectService = ProjectService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(client.name),
      ),
      body: StreamBuilder<List<ProjectModel>>(
        stream: _projectService.getClientProjects(client.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final projects = snapshot.data ?? const <ProjectModel>[];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.accent,
                        child: Text(client.name.isNotEmpty ? client.name[0].toUpperCase() : 'C'),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(client.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(client.email, style: const TextStyle(color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Text(client.phone, style: const TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProjectFormScreen(client: client)),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Projects', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  Text('${projects.length} total', style: const TextStyle(color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 12),
              if (projects.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Text('No projects have been created for this client yet.'),
                  ),
                )
              else
                ...projects.map(
                  (project) => ProjectCard(
                    project: project,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProjectFormScreen(
                            client: client,
                            project: project,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
