import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/auth_page.dart';
import 'features/bookings/booking_page.dart';
import 'features/feed/feed_widget.dart';
import 'features/host/host_page.dart';
import 'features/profile/profile_page.dart';
import 'features/search/search_page.dart';
import 'services/api_client.dart';
import 'shared/login_dialog.dart';
import 'state/app_state.dart';

import 'features/chat/chat_page.dart';

void main() {
  runApp(const ProviderScope(child: SportsApp()));
}

class SportsApp extends ConsumerWidget {
  const SportsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(appLoadingProvider) || ref.watch(dashboardSummaryProvider).isLoading || ref.watch(authProvider).isBusy;
    return MaterialApp(
      title: 'Sports Social',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F9FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF003EC7),
          surface: const Color(0xFFF7F9FB),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.7),
          headlineSmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
          titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.2),
          titleMedium: TextStyle(fontWeight: FontWeight.w600),
          titleSmall: TextStyle(fontWeight: FontWeight.w600),
          labelLarge: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.3),
          labelMedium: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.2),
          labelSmall: TextStyle(fontWeight: FontWeight.w500, letterSpacing: 0.1),
          bodyLarge: TextStyle(fontWeight: FontWeight.w400, height: 1.45),
          bodyMedium: TextStyle(fontWeight: FontWeight.w400, height: 1.4),
          bodySmall: TextStyle(fontWeight: FontWeight.w400, height: 1.35),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9FB),
          foregroundColor: Color(0xFF003EC7),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF2F4F6),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE0E3E5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF003EC7), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFFDDE1FF),
        ),
      ),
      home: Stack(
        children: [
          const Shell(),
          if (isBusy)
            Container(
              color: Colors.black.withValues(alpha: 0.08),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class Shell extends ConsumerWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(appTabProvider);
    final auth = ref.watch(authProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final summary = summaryAsync.value ?? DashboardSummaryData.fallback();

    final feed = summary.feedItems;
    final nearbyCourts = summary.courtAvailability
        .map(
          (court) => {
            'title': court['court']?.toString() ?? '',
            'meta': court['slots'] is List ? (court['slots'] as List).take(2).join(' · ') : '',
          },
        )
        .toList();
    final popularSessions = summary.approvals
        .map(
          (approval) => {
            'title': approval['name']?.toString() ?? '',
            'meta': '${approval['status']?.toString() ?? ''} · ${approval['note']?.toString() ?? ''}',
          },
        )
        .toList();
    final bookings = summary.approvals
        .map(
          (approval) => {
            'title': approval['name']?.toString() ?? '',
            'meta': '${approval['status']?.toString() ?? ''} • ${approval['note']?.toString() ?? ''}',
            'status': approval['status']?.toString() ?? 'Pending',
            'accent': approval['color'] == '#005a3c'
                ? const Color(0xFF005A3C)
                : approval['color'] == '#0d1c2f'
                    ? const Color(0xFF0D1C2F)
                    : const Color(0xFF003EC7),
            'icon': Icons.calendar_month,
          },
        )
        .toList();
    final profileMetrics = summary.metrics;

    final pages = <Widget>[
      FeedWidget(items: feed),
      SearchPage(
        nearbyCourts: nearbyCourts,
        popularSessions: popularSessions,
      ),
      const ChatPage(),
      BookingPage(bookings: bookings),
      ProfilePage(
        profile: auth.profile,
        metrics: profileMetrics,
      ),
    ];
    final selectedNavIndex = tab >= 3 ? tab + 1 : tab;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Athleto'),
        actions: auth.isAuthenticated
            ? [
                TextButton(
                  onPressed: auth.signOut,
                  child: const Text('Sign out'),
                ),
              ]
            : [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const AuthPage()),
                    );
                  },
                  child: const Text('Sign in'),
                ),
              ],
      ),
      body: IndexedStack(index: tab, children: pages),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (!auth.isAuthenticated) {
            showLoginRequiredDialog(context);
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HostPage(),
            ),
          );
        },
        backgroundColor: const Color(0xFF003EC7),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedNavIndex,
        onDestinationSelected: (value) {
          if (value == 3) {
            if (!auth.isAuthenticated) {
              showLoginRequiredDialog(context);
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HostPage(),
              ),
            );
            return;
          }
          final requestedTab = value < 3 ? value : value - 1;
          if (requestedTab >= 3 && !auth.isAuthenticated) {
            showLoginRequiredDialog(context);
            return;
          }
          ref.read(appTabProvider.notifier).state = requestedTab;
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Host'),
          NavigationDestination(icon: Icon(Icons.event_available_outlined), selectedIcon: Icon(Icons.event_available), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
