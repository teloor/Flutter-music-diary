import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:music_diary/constants/app_strings.dart';
import 'package:music_diary/repositories/auth_repository.dart';
import 'package:music_diary/screens/login_screen.dart';
import 'package:music_diary/screens/statistics_screen.dart';
import 'package:music_diary/services/sentry_service.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showStatsAction;
  final bool isHomeScreen;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showStatsAction = true,
    this.isHomeScreen = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String _getUserDisplayName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return AppStrings.defaultUser;
    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    if (user.email != null) {
      return user.email!.split('@')[0];
    }
    return AppStrings.defaultUser;
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      elevation: 1,
      leading: isHomeScreen
          ? const IconButton(
              icon: Icon(Icons.home),
              onPressed: null,
              tooltip: AppStrings.homeButton,
            )
          : IconButton(
              icon: const Icon(Icons.home),
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              tooltip: 'На головну',
            ),
      title: Text(title),
      actions: [
        // push-повідомлення
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
          tooltip: AppStrings.notificationsButton,
        ),
        // Профіль
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'test_sentry_error') {
                await SentryService.createFatalError(
                  'Тестова фатальна помилка для Sentry',
                );
              } else if (value == 'stats') {
                if (showStatsAction) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StatisticsScreen(),
                    ),
                  );
                }
              } else if (value == 'logout') {
                await AuthRepository().signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              }
            },
            itemBuilder: (BuildContext context) {
              final List<PopupMenuEntry<String>> menuItems = [];

              menuItems.add(
                const PopupMenuItem<String>(
                  value: 'test_sentry_error',
                  child: Row(
                    children: [
                      Icon(Icons.bug_report, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Тест Sentry'),
                    ],
                  ),
                ),
              );

              menuItems.add(const PopupMenuDivider());

              if (showStatsAction) {
                menuItems.add(
                  const PopupMenuItem<String>(
                    value: 'stats',
                    child: Row(
                      children: [
                        Icon(Icons.bar_chart_outlined, color: Colors.black54),
                        SizedBox(width: 8),
                        Text(AppStrings.statsMenuItem),
                      ],
                    ),
                  ),
                );
              }

              menuItems.add(
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.black54),
                      SizedBox(width: 8),
                      Text(AppStrings.logoutMenuItem),
                    ],
                  ),
                ),
              );

              return menuItems;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 20, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    _getUserDisplayName(),
                    style: TextStyle(
                      color: Colors.blue[900],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
