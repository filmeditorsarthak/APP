import 'package:cinexa/models/user_model.dart';
import 'package:cinexa/providers/auth_provider.dart';
import 'package:cinexa/screens/admin/admin_dashboard_screen.dart';
import 'package:cinexa/screens/client/client_home_screen.dart';
import 'package:cinexa/screens/shared/chat_screen.dart';
import 'package:cinexa/screens/shared/files_screen.dart';
import 'package:cinexa/screens/shared/notifications_screen.dart';
import 'package:cinexa/screens/shared/payment_screen.dart';
import 'package:cinexa/screens/shared/profile_screen.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  Future<int> _notificationCount(UserModel user) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.id)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .get();
    return snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final role = user.role;
    final List<_NavItem> items = role == 'admin'
        ? [
            const _NavItem(label: 'Dashboard', icon: Icons.dashboard_outlined, screen: AdminDashboardScreen()),
            const _NavItem(label: 'Chat', icon: Icons.chat_bubble_outline, screen: ChatScreen()),
            const _NavItem(label: 'Payment', icon: Icons.credit_card_outlined, screen: PaymentScreen()),
            const _NavItem(label: 'Profile', icon: Icons.person_outline, screen: ProfileScreen()),
          ]
        : [
            const _NavItem(label: 'Home', icon: Icons.home_outlined, screen: ClientHomeScreen()),
            const _NavItem(label: 'Files', icon: Icons.folder_outlined, screen: FilesScreen()),
            const _NavItem(label: 'Chat', icon: Icons.chat_bubble_outline, screen: ChatScreen()),
            const _NavItem(label: 'Payment', icon: Icons.credit_card_outlined, screen: PaymentScreen()),
            const _NavItem(label: 'Profile', icon: Icons.person_outline, screen: ProfileScreen()),
          ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: items.map((item) => item.screen).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.bg,
        height: 76,
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: items.map((item) {
          final isNotificationsTarget = item.label == 'Profile';
          Widget icon = Icon(item.icon);

          if (isNotificationsTarget) {
            return FutureBuilder<int>(
              future: _notificationCount(user),
              builder: (context, snapshot) {
                final unread = snapshot.data ?? 0;
                return NavigationDestination(
                  icon: Badge(
                    label: Text(unread > 9 ? '9+' : unread.toString()),
                    isLabelVisible: unread > 0,
                    backgroundColor: AppColors.accent,
                    child: Icon(item.icon),
                  ),
                  selectedIcon: Badge(
                    label: Text(unread > 9 ? '9+' : unread.toString()),
                    isLabelVisible: unread > 0,
                    backgroundColor: AppColors.accent,
                    child: Icon(item.icon),
                  ),
                  label: item.label,
                );
              },
            );
          }

          return NavigationDestination(icon: icon, selectedIcon: icon, label: item.label);
        }).toList(),
      ),
      floatingActionButton: role == 'admin'
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                );
              },
              backgroundColor: AppColors.accent,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon, required this.screen});

  final String label;
  final IconData icon;
  final Widget screen;
}
