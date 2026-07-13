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

  Future<DashboardSummaryData> loadDashboardSummary(String? token) async {
    final json = await _getJson('/api/v1/dashboard/summary', headers: {
      if (token != null) 'Authorization': 'Bearer $token',
    });
    return DashboardSummaryData(
      metrics: _parseMetrics(json['metrics']),
      courtAvailability: _parseObjectList(json['court_availability']),
      venues: _parseObjectList(json['venues']),
      approvals: _parseObjectList(json['approvals']),
      classes: _parseObjectList(json['classes']),
      workspaceTree: _parseObjectList(json['workspace_tree']),
      feedItems: _parseStringObjectList(json['feed_items']),
      agenda: _parseObjectList(json['agenda']),
    );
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

  Future<List<Map<String, dynamic>>> loadCourts(String? accessToken) async {
    final headers = <String, String>{};
    if (accessToken != null) headers['Authorization'] = 'Bearer $accessToken';
    return _getJsonList('/api/v1/courts', headers: headers);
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

  Future<void> leaveSession(String sessionId, String userId, String accessToken) async {
    await _delete('/api/v1/sessions/$sessionId/participants/$userId', headers: {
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

  // --- Venue CRUD ---

  Future<Map<String, dynamic>> createVenue(String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/venues', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> getVenue(String venueId, String? accessToken) async {
    final headers = <String, String>{};
    if (accessToken != null) headers['Authorization'] = 'Bearer $accessToken';
    return _getJson('/api/v1/venues/$venueId', headers: headers);
  }

  Future<Map<String, dynamic>> updateVenue(String venueId, String accessToken, Map<String, dynamic> payload) async {
    return _putJson('/api/v1/venues/$venueId', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Court CRUD ---

  Future<Map<String, dynamic>> createCourt(String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/courts', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> getCourt(String courtId, String? accessToken) async {
    final headers = <String, String>{};
    if (accessToken != null) headers['Authorization'] = 'Bearer $accessToken';
    return _getJson('/api/v1/courts/$courtId', headers: headers);
  }

  Future<Map<String, dynamic>> updateCourt(String courtId, String accessToken, Map<String, dynamic> payload) async {
    return _putJson('/api/v1/courts/$courtId', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<void> deleteCourt(String courtId, String accessToken) async {
    await _delete('/api/v1/courts/$courtId', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> getCourtAvailability(String courtId, String date, String accessToken) async {
    return _getJson('/api/v1/courts/$courtId/availability?date=$date', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Manager ---

  Future<List<Map<String, dynamic>>> getManagedVenues(String accessToken) async {
    return _getJsonList('/api/v1/manager/venues', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> getManagerStats(String accessToken) async {
    return _getJson('/api/v1/manager/stats', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Court blocks ---

  Future<Map<String, dynamic>> createCourtBlock(String courtId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/courts/$courtId/blocks', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<List<Map<String, dynamic>>> listCourtBlocks(String courtId, String accessToken) async {
    return _getJsonList('/api/v1/courts/$courtId/blocks', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<void> deleteCourtBlock(String courtId, String blockId, String accessToken) async {
    await _delete('/api/v1/courts/$courtId/blocks/$blockId', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Court bookings (manager) ---

  Future<List<Map<String, dynamic>>> getCourtBookings(String courtId, String accessToken) async {
    return _getJsonList('/api/v1/bookings/court/$courtId', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> updateBookingStatus(String bookingId, String status, String accessToken) async {
    return _putJson('/api/v1/bookings/$bookingId/status', body: {'status': status}, headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Court posts ---

  Future<Map<String, dynamic>> createCourtPost(String courtId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/courts/$courtId/posts', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<List<Map<String, dynamic>>> listCourtPosts(String courtId, String? accessToken) async {
    final headers = <String, String>{};
    if (accessToken != null) headers['Authorization'] = 'Bearer $accessToken';
    return _getJsonList('/api/v1/courts/$courtId/posts', headers: headers);
  }

  // --- Search ---

  Future<List<Map<String, dynamic>>> searchCourts(String accessToken, {required double lat, required double lon, double radiusKm = 10, String? sport, String? surface, double? maxPrice, bool? openNow}) async {
    final params = <String, String>{
      'lat': lat.toString(),
      'lon': lon.toString(),
      'radius_km': radiusKm.toString(),
    };
    if (sport != null) params['sport'] = sport;
    if (surface != null) params['surface'] = surface;
    if (maxPrice != null) params['max_price'] = maxPrice.toString();
    if (openNow == true) params['open_now'] = 'true';
    final qs = params.entries.map((e) => '${e.key}=${e.value}').join('&');
    return _getJsonList('/api/v1/search?$qs', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Register with role ---

  Future<AuthSession> registerWithRole(String email, String password, String displayName, {String? phoneNumber, String? role}) async {
    final result = await _postJson(
      '/api/v1/auth/register',
      body: {
        'email': email,
        'password': password,
        'display_name': displayName,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (role != null) 'role': role,
      },
    );
    return AuthSession(
      accessToken: result['access_token'] as String,
      user: Map<String, dynamic>.from(result['user'] as Map),
      profile: result['profile'] == null ? null : Map<String, dynamic>.from(result['profile'] as Map),
    );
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

  Future<Map<String, dynamic>> _putJson(String path, {required Map<String, dynamic> body, Map<String, String>? headers}) async {
    final response = await http.put(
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

  Future<void> _delete(String path, {Map<String, String>? headers}) async {
    final response = await http.delete(Uri.parse('$baseUrl$path'), headers: {
      'Accept': 'application/json',
      ...?headers,
    });
    _ensureSuccess(response);
  }

  Future<http.MultipartRequest> _multipartRequest(String method, String path, {Map<String, String>? headers}) async {
    final request = http.MultipartRequest(method, Uri.parse('$baseUrl$path'));
    if (headers != null) request.headers.addAll(headers);
    return request;
  }

  // --- Image upload ---

  Future<Map<String, dynamic>> presignUpload(String accessToken, String filename, String contentType) async {
    return _postJson('/api/v1/media/presign', body: {'filename': filename, 'content_type': contentType}, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> uploadFile(String accessToken, String filePath) async {
    final request = await _multipartRequest('POST', '/api/v1/media/upload', headers: {'Authorization': 'Bearer $accessToken'});
    final file = await http.MultipartFile.fromPath('file', filePath);
    request.files.add(file);
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    _ensureSuccess(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> addVenueImage(String venueId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/venues/$venueId/images', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<void> deleteVenueImage(String venueId, String assetId, String accessToken) async {
    await _delete('/api/v1/venues/$venueId/images/$assetId', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> addCourtImage(String courtId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/courts/$courtId/images', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<void> deleteCourtImage(String courtId, String assetId, String accessToken) async {
    await _delete('/api/v1/courts/$courtId/images/$assetId', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Public user profile ---

  Future<Map<String, dynamic>> getPublicProfile(String userId) async {
    return _getJson('/api/v1/users/$userId/public-profile');
  }

  Future<Map<String, dynamic>> getFullProfile(String accessToken) async {
    return _getJson('/api/v1/users/me/full-profile', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- My / Hosted sessions ---

  Future<List<Map<String, dynamic>>> getMySessions(String accessToken) async {
    return _getJsonList('/api/v1/sessions/my', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<List<Map<String, dynamic>>> getHostedSessions(String accessToken) async {
    return _getJsonList('/api/v1/sessions/hosted', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> updateParticipantStatus(String sessionId, String userId, String status, String accessToken) async {
    return _putJson(
      '/api/v1/sessions/$sessionId/participants/$userId/status',
      body: {'status': status},
      headers: {'Authorization': 'Bearer $accessToken'},
    );
  }

  // --- Session group page ---

  Future<Map<String, dynamic>> getSession(String sessionId, String? accessToken) async {
    final headers = <String, String>{};
    if (accessToken != null) headers['Authorization'] = 'Bearer $accessToken';
    return _getJson('/api/v1/sessions/$sessionId', headers: headers);
  }

  Future<List<Map<String, dynamic>>> getSessionParticipants(String sessionId, String accessToken) async {
    return _getJsonList('/api/v1/sessions/$sessionId/participants', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<List<Map<String, dynamic>>> getSessionPosts(String sessionId) async {
    return _getJsonList('/api/v1/sessions/$sessionId/posts');
  }

  Future<Map<String, dynamic>> createSessionPost(String sessionId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/sessions/$sessionId/posts', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<List<Map<String, dynamic>>> getSessionReviews(String sessionId) async {
    return _getJsonList('/api/v1/sessions/$sessionId/reviews');
  }

  Future<Map<String, dynamic>> createSessionReview(String sessionId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/sessions/$sessionId/reviews', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Court reviews ---

  Future<Map<String, dynamic>> createCourtReview(String courtId, String accessToken, Map<String, dynamic> payload) async {
    return _postJson('/api/v1/courts/$courtId/reviews', body: payload, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> listCourtReviews(String courtId) async {
    return _getJson('/api/v1/courts/$courtId/reviews');
  }

  Future<List<Map<String, dynamic>>> listMyReviews(String accessToken) async {
    return _getJsonList('/api/v1/reviews/me', headers: {'Authorization': 'Bearer $accessToken'});
  }

  // --- Notifications ---

  Future<void> registerFCMToken(String accessToken, String fcmToken) async {
    await _postJson('/api/v1/notifications/register', body: {'fcm_token': fcmToken}, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<Map<String, dynamic>> listNotifications(String accessToken, {bool unreadOnly = false}) async {
    final qs = unreadOnly ? '?unread_only=true' : '';
    return _getJson('/api/v1/notifications$qs', headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<void> markNotificationRead(String notificationId, String accessToken) async {
    await _putJson('/api/v1/notifications/$notificationId/read', body: {}, headers: {'Authorization': 'Bearer $accessToken'});
  }

  Future<void> markAllNotificationsRead(String accessToken) async {
    await _putJson('/api/v1/notifications/read-all', body: {}, headers: {'Authorization': 'Bearer $accessToken'});
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw HttpException('Request failed with ${response.statusCode}');
  }

  List<Map<String, String>> _parseMetrics(dynamic raw) {
    if (raw is! List) {
      return <Map<String, String>>[];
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
