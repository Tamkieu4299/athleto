import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import '../services/api_client.dart';

final authProvider = ChangeNotifierProvider<AuthController>((ref) => AuthController());
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final dashboardSummaryProvider = FutureProvider<DashboardSummaryData>((ref) async {
  final client = ref.watch(apiClientProvider);
  return client.loadDashboardSummary();
});
List<Map<String, dynamic>> _fallbackSessions() => const [
      {'id': 'session_1', 'title': 'Open Match', 'sport_type': 'Basketball', 'skill_level': 'Intermediate', 'status': 'open', 'approval_mode': 'auto_accept'},
      {'id': 'session_2', 'title': 'Club Session', 'sport_type': 'Running', 'skill_level': 'All levels', 'status': 'open', 'approval_mode': 'manual_verify'},
      {'id': 'session_3', 'title': 'Coach Class', 'sport_type': 'Tennis', 'skill_level': 'Advanced', 'status': 'scheduled', 'approval_mode': 'manual_verify'},
    ];

List<Map<String, dynamic>> _fallbackCourts() => const [
      {'id': 'court_1', 'name': 'Sunset Park Court', 'sport_type': 'Basketball', 'skill_level': 'Intermediate', 'status': 'open', 'location': {'name': 'Brooklyn, NY'}},
      {'id': 'court_2', 'name': 'Central Courts', 'sport_type': 'Tennis', 'skill_level': 'All levels', 'status': 'open', 'location': {'name': 'Downtown'}},
      {'id': 'court_3', 'name': 'Riverside Arena', 'sport_type': 'Multi-sport', 'skill_level': 'Competitive', 'status': 'maintenance', 'location': {'name': 'Riverside'}},
    ];

List<Map<String, dynamic>> _fallbackVenues() => const [
      {'id': 'venue_1', 'name': 'Metropolitan Arena', 'address': 'Metropolitan Arena', 'status': 'active'},
      {'id': 'venue_2', 'name': 'Sunset Park Courts', 'address': 'Sunset Park', 'status': 'active'},
    ];

List<Map<String, dynamic>> _fallbackWorkspaces() => const [
      {'id': 'workspace_1', 'name': 'Coach Workspace', 'workspace_type': 'coach', 'status': 'active'},
      {'id': 'workspace_2', 'name': 'Venue Workspace', 'workspace_type': 'venue', 'status': 'active'},
      {'id': 'workspace_3', 'name': 'Club Workspace', 'workspace_type': 'club', 'status': 'active'},
    ];

List<Map<String, dynamic>> _fallbackClasses() => const [
      {'id': 'class_1', 'title': 'Beginner Fundamentals', 'sport_type': 'Basketball', 'skill_level': 'Beginner', 'status': 'published'},
      {'id': 'class_2', 'title': 'Strength Circuit', 'sport_type': 'Fitness', 'skill_level': 'Intermediate', 'status': 'published'},
      {'id': 'class_3', 'title': 'Advanced Match Play', 'sport_type': 'Tennis', 'skill_level': 'Advanced', 'status': 'published'},
    ];

List<Map<String, dynamic>> _fallbackBookings() => const [
      {'id': 'booking_1', 'court_id': 'court_1', 'start_time': 'Today 5:30 PM', 'status': 'confirmed'},
      {'id': 'booking_2', 'court_id': 'court_2', 'start_time': 'Today 7:00 PM', 'status': 'pending'},
      {'id': 'booking_3', 'court_id': 'court_3', 'start_time': 'Tomorrow 10:00 AM', 'status': 'confirmed'},
    ];

List<Map<String, dynamic>> _fallbackReviews() => const [
      {'id': 'review_1', 'session_id': 'session_1', 'reviewed_user_id': 'user_1', 'rating': 5, 'comment': 'Great host, clear communication'},
      {'id': 'review_2', 'session_id': 'session_2', 'reviewed_user_id': 'user_2', 'rating': 5, 'comment': 'Strong pace and fair play'},
      {'id': 'review_3', 'session_id': 'session_3', 'reviewed_user_id': 'user_3', 'rating': 4, 'comment': 'Best class scheduling'},
    ];

final sessionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackSessions();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadSessions(auth.accessToken!);
  } catch (_) {
    return _fallbackSessions();
  }
});

final courtsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackCourts();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadCourts(auth.accessToken!);
  } catch (_) {
    return _fallbackCourts();
  }
});

final venuesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackVenues();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadVenues(auth.accessToken!);
  } catch (_) {
    return _fallbackVenues();
  }
});

final workspacesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackWorkspaces();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadWorkspaces(auth.accessToken!);
  } catch (_) {
    return _fallbackWorkspaces();
  }
});

final classesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackClasses();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadClasses(auth.accessToken!);
  } catch (_) {
    return _fallbackClasses();
  }
});

final bookingsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackBookings();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadBookings(auth.accessToken!);
  } catch (_) {
    return _fallbackBookings();
  }
});

final reviewsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null || auth.accessToken == 'local-demo-token') {
    return _fallbackReviews();
  }
  final client = ref.watch(apiClientProvider);
  try {
    return await client.loadReviews(auth.accessToken!);
  } catch (_) {
    return _fallbackReviews();
  }
});
final appLoadingProvider = StateProvider<bool>((ref) => false);
final appTabProvider = StateProvider<int>((ref) => 0);
