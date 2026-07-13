import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_controller.dart';
import '../services/api_client.dart';

final authProvider = ChangeNotifierProvider<AuthController>((ref) => AuthController());
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final dashboardSummaryProvider = FutureProvider<DashboardSummaryData>((ref) async {
  final client = ref.watch(apiClientProvider);
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return const DashboardSummaryData(
      metrics: [], courtAvailability: [], venues: [], approvals: [],
      classes: [], workspaceTree: [], feedItems: [], agenda: [],
    );
  }
  return client.loadDashboardSummary(auth.accessToken!);
});

final sessionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.loadSessions(auth.accessToken!);
});

final courtsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  final client = ref.watch(apiClientProvider);
  return client.loadCourts(auth.isAuthenticated ? auth.accessToken : null);
});

final venuesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.loadVenues(auth.accessToken!);
});

final workspacesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.loadWorkspaces(auth.accessToken!);
});

final classesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.loadClasses(auth.accessToken!);
});

final bookingsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.loadBookings(auth.accessToken!);
});

final reviewsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.loadReviews(auth.accessToken!);
});

final managedVenuesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.getManagedVenues(auth.accessToken!);
});

final managerStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <String, dynamic>{};
  }
  final client = ref.watch(apiClientProvider);
  return client.getManagerStats(auth.accessToken!);
});

final appLoadingProvider = StateProvider<bool>((ref) => false);
final appTabProvider = StateProvider<int>((ref) => 0);

final notificationsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return {'notifications': <dynamic>[], 'unread_count': 0};
  }
  final client = ref.watch(apiClientProvider);
  return client.listNotifications(auth.accessToken!);
});

final courtReviewsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, courtId) async {
  final client = ref.watch(apiClientProvider);
  return client.listCourtReviews(courtId);
});

final myFullProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) return null;
  final client = ref.watch(apiClientProvider);
  return client.getFullProfile(auth.accessToken!);
});

final mySessionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.getMySessions(auth.accessToken!);
});

final hostedSessionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated || auth.accessToken == null) {
    return <Map<String, dynamic>>[];
  }
  final client = ref.watch(apiClientProvider);
  return client.getHostedSessions(auth.accessToken!);
});
