import 'dart:convert';

import 'package:http/http.dart' as http;

class DashboardSummaryData {
  final List<Map<String, String>> metrics;
  final List<Map<String, dynamic>> courtAvailability;
  final List<Map<String, dynamic>> venues;
  final List<Map<String, dynamic>> approvals;
  final List<Map<String, dynamic>> classes;
  final List<Map<String, dynamic>> workspaceTree;
  final List<Map<String, String>> feedItems;
  final List<Map<String, dynamic>> agenda;

  const DashboardSummaryData({
    required this.metrics,
    required this.courtAvailability,
    required this.venues,
    required this.approvals,
    required this.classes,
    required this.workspaceTree,
    required this.feedItems,
    required this.agenda,
  });

  factory DashboardSummaryData.fallback() {
    return const DashboardSummaryData(
      metrics: [
        {'label': 'Open courts', 'value': '12', 'tone': '#003ec7'},
        {'label': 'Pending approvals', 'value': '7', 'tone': '#005a3c'},
        {'label': 'Upcoming classes', 'value': '18', 'tone': '#0d1c2f'},
      ],
      courtAvailability: [
        {'court': 'Court A', 'slots': ['Open', 'Open', 'Booked', 'Booked', 'Open', 'Open', 'Open']},
        {'court': 'Court B', 'slots': ['Open', 'Pending', 'Pending', 'Booked', 'Open', 'Open', 'Open']},
        {'court': 'Court C', 'slots': ['Booked', 'Booked', 'Open', 'Open', 'Open', 'Maintenance', 'Open']},
      ],
      venues: [
        {'name': 'Metropolitan Arena', 'courts': 4, 'occupancy': '82%', 'next': 'Training class at 6:00 PM'},
        {'name': 'Sunset Park Courts', 'courts': 3, 'occupancy': '64%', 'next': 'Open match at 6:30 PM'},
        {'name': 'Riverside Center', 'courts': 2, 'occupancy': '48%', 'next': 'Approval queue pending'},
      ],
      approvals: [
        {'name': 'Court B / 09:30', 'user': 'Nadia K.', 'status': 'Pending', 'note': 'Tennis · intermediate', 'color': '#003ec7'},
        {'name': 'Session / 18:00', 'user': 'Leo P.', 'status': 'Approved', 'note': 'Basketball · pro', 'color': '#005a3c'},
        {'name': 'Class / Sat 10:00', 'user': 'Coach Maya', 'status': 'Pending', 'note': 'Strength training', 'color': '#0d1c2f'},
      ],
      classes: [
        {'title': 'Beginner Fundamentals', 'time': 'Mon 18:00', 'coach': 'Coach Maya', 'seats': '10/12'},
        {'title': 'Strength Circuit', 'time': 'Wed 19:00', 'coach': 'Coach Ben', 'seats': '8/10'},
        {'title': 'Advanced Match Play', 'time': 'Sat 10:00', 'coach': 'Coach Leo', 'seats': '6/8'},
      ],
      workspaceTree: [
        {'label': 'Coach Workspace', 'tone': '#003ec7', 'children': ['Training blocks', 'Attendee roster', 'Class approvals']},
        {'label': 'Venue Workspace', 'tone': '#005a3c', 'children': ['Court inventory', 'Booking calendar', 'Availability sync']},
        {'label': 'Club Workspace', 'tone': '#0d1c2f', 'children': ['Session feed', 'Chat thread', 'Review history']},
      ],
      feedItems: [
        {'type': 'achievement', 'title': '10K run completed', 'subtitle': 'Daily mission unlocked'},
        {'type': 'match', 'title': 'Nearby open match', 'subtitle': 'Basketball · Intermediate'},
      ],
      agenda: [
        {'time': '08:00', 'label': 'Sync venue calendars', 'tone': '#003ec7'},
        {'time': '10:00', 'label': 'Approve pending bookings', 'tone': '#005a3c'},
        {'time': '13:00', 'label': 'Publish class roster', 'tone': '#0d1c2f'},
        {'time': '17:00', 'label': 'Review coach workspace', 'tone': '#8a5b00'},
      ],
    );
  }
}

class AuthSession {
  final String accessToken;
  final Map<String, dynamic> user;
  final Map<String, dynamic>? profile;

  const AuthSession({
    required this.accessToken,
    required this.user,
    this.profile,
  });
}

class ApiClient {
  ApiClient({String? baseUrl})
      : baseUrl = (baseUrl ?? const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000'))
            .replaceFirst(RegExp(r'/$'), '');

  final String baseUrl;

  Future<DashboardSummaryData> loadDashboardSummary() async {
    try {
      final json = await _getJson('/api/v1/dashboard/summary');
      return DashboardSummaryData(
        metrics: _parseMetrics(json['metrics']),
        courtAvailability: _parseObjectList(json['court_availability']),
        venues: _parseObjectList(json['venues']),
        approvals: _parseObjectList(json['approvals']),
        classes: _parseObjectList(json['classes']),
        workspaceTree: _parseObjectList(json['workspace_tree']),
        feedItems: _parseStringObjectList(json['feed_items']).isNotEmpty
            ? _parseStringObjectList(json['feed_items'])
            : DashboardSummaryData.fallback().feedItems,
        agenda: _parseObjectList(json['agenda']),
      );
    } catch (_) {
      return DashboardSummaryData.fallback();
    }
  }

  Future<AuthSession> login(String email, String password) async {
    final result = await _postJson(
      '/api/v1/auth/login',
      body: {'email': email, 'password': password},
    );
    return AuthSession(
      accessToken: result['access_token'] as String,
      user: Map<String, dynamic>.from(result['user'] as Map),
      profile: result['profile'] == null ? null : Map<String, dynamic>.from(result['profile'] as Map),
    );
  }

  Future<AuthSession> register(String email, String password, String displayName, {String? phoneNumber}) async {
    final result = await _postJson(
      '/api/v1/auth/register',
      body: {
        'email': email,
        'password': password,
        'display_name': displayName,
        if (phoneNumber != null) 'phone_number': phoneNumber,
      },
    );
    return AuthSession(
      accessToken: result['access_token'] as String,
      user: Map<String, dynamic>.from(result['user'] as Map),
      profile: result['profile'] == null ? null : Map<String, dynamic>.from(result['profile'] as Map),
    );
  }

  Future<Map<String, dynamic>> loadProfile(String accessToken) async {
    return _getJson('/api/v1/profile/me', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<Map<String, dynamic>> createSession(
    String accessToken,
    Map<String, dynamic> payload,
  ) async {
    return _postJson(
      '/api/v1/sessions',
      body: payload,
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );
  }

  Future<List<Map<String, dynamic>>> loadSessions(String accessToken) async {
    return _getJsonList('/api/v1/sessions', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<List<Map<String, dynamic>>> loadCourts(String accessToken) async {
    return _getJsonList('/api/v1/courts', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<List<Map<String, dynamic>>> loadVenues(String accessToken) async {
    return _getJsonList('/api/v1/venues', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<List<Map<String, dynamic>>> loadWorkspaces(String accessToken) async {
    return _getJsonList('/api/v1/workspaces', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<List<Map<String, dynamic>>> loadClasses(String accessToken) async {
    return _getJsonList('/api/v1/classes', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<List<Map<String, dynamic>>> loadBookings(String accessToken) async {
    return _getJsonList('/api/v1/bookings', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<List<Map<String, dynamic>>> loadReviews(String accessToken, {String? sessionId}) async {
    final path = sessionId == null ? '/api/v1/reviews' : '/api/v1/reviews?session_id=$sessionId';
    return _getJsonList(path, headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<Map<String, dynamic>> getChatThread(String sessionId, String accessToken) async {
    return _getJson('/api/v1/sessions/$sessionId/chat', headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<Map<String, dynamic>> joinSession(String sessionId, String accessToken) async {
    return _postJson('/api/v1/sessions/$sessionId/join', body: {}, headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<Map<String, dynamic>> createBooking(String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/bookings', body: payload, headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<Map<String, dynamic>> sendMessage(String sessionId, String accessToken, String text) async {
    return _postJson('/api/v1/sessions/$sessionId/chat', body: {'message_text': text}, headers: {
      'Authorization': 'Bearer $accessToken',
    });
  }

  Future<Map<String, dynamic>> _getJson(String path, {Map<String, String>? headers}) async {
    final response = await http.get(Uri.parse('$baseUrl$path'), headers: {
      'Accept': 'application/json',
      ...?headers,
    });
    _ensureSuccess(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _postJson(String path, {required Map<String, dynamic> body, Map<String, String>? headers}) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        ...?headers,
      },
      body: jsonEncode(body),
    );
    _ensureSuccess(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> _getJsonList(String path, {Map<String, String>? headers}) async {
    final response = await http.get(Uri.parse('$baseUrl$path'), headers: {
      'Accept': 'application/json',
      ...?headers,
    });
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      return <Map<String, dynamic>>[];
    }
    return decoded.whereType<Map>().map((item) => item.map((key, value) => MapEntry(key.toString(), value))).toList();
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw HttpException('Request failed with ${response.statusCode}');
  }

  List<Map<String, String>> _parseMetrics(dynamic raw) {
    if (raw is! List) {
      return DashboardSummaryData.fallback().metrics;
    }
    return raw
        .whereType<Map>()
        .map(
          (item) => {
            'label': item['label']?.toString() ?? '',
            'value': item['value']?.toString() ?? '',
            'tone': item['tone']?.toString() ?? '#003ec7',
          },
        )
        .toList();
  }

  List<Map<String, dynamic>> _parseObjectList(dynamic raw) {
    if (raw is! List) {
      return <Map<String, dynamic>>[];
    }
    return raw.whereType<Map>().map((item) => item.map((key, value) => MapEntry(key.toString(), value))).toList();
  }

  List<Map<String, String>> _parseStringObjectList(dynamic raw) {
    if (raw is! List) {
      return <Map<String, String>>[];
    }
    return raw
        .whereType<Map>()
        .map(
          (item) => item.map(
            (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
          ),
        )
        .toList();
  }
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);

  @override
  String toString() => message;
}
