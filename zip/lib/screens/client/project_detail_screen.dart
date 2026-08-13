import 'package:cinexa/models/project_model.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:cinexa/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final ProjectModel project;

  @override
  Widget build(BuildContext context) {
    final updated = DateFormat('MMM d, yyyy • h:mm a').format(project.updatedAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StatusBadge(status: project.status),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Description', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Text(
                    project.description,
                    style: const TextStyle(color: AppColors.textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Last updated', style: TextStyle(color: AppColors.textSecondary)),
                      Text(updated, style: const TextStyle(color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Status', style: TextStyle(color: AppColors.textSecondary)),
                      StatusBadge(status: project.status),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 12,
                value: _progressForStatus(project.status),
                backgroundColor: AppColors.border,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(_progressForStatus(project.status) * 100).round()}% complete',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  double _progressForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 1.0;
      case 'on hold':
        return 0.35;
      case 'in progress':
      default:
        return 0.7;
    }
  }
}
