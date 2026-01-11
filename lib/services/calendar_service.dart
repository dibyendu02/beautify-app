import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/config/app_config.dart';

class CalendarService {
  static const _storage = FlutterSecureStorage();
  static late Dio _dio;

  static void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          print('Calendar API Error: ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  static Future<String?> _getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  static Future<CalendarIntegrationData?> getCalendarIntegration() async {
    try {
      final response = await _dio.get('/calendar/integration');
      return CalendarIntegrationData.fromJson(response.data);
    } on DioException catch (e) {
      print('Error getting calendar integration: ${e.message}');
      return null;
    }
  }

  static Future<String?> getGoogleCalendarAuthUrl() async {
    try {
      final response = await _dio.post('/calendar/connect/google', data: {});
      return response.data['authUrl'];
    } on DioException catch (e) {
      print('Error getting auth URL: ${e.message}');
      return null;
    }
  }

  static Future<bool> connectGoogleCalendar(String authCode) async {
    try {
      await _dio.post('/calendar/connect/google', data: {'code': authCode});
      return true;
    } on DioException catch (e) {
      print('Error connecting Google Calendar: ${e.message}');
      return false;
    }
  }

  static Future<bool> disconnectCalendar() async {
    try {
      await _dio.delete('/calendar/disconnect');
      return true;
    } on DioException catch (e) {
      print('Error disconnecting calendar: ${e.message}');
      return false;
    }
  }

  static Future<bool> updateCalendarSettings({
    bool? syncEnabled,
    bool? autoCreateEvents,
    List<int>? reminderMinutes,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (syncEnabled != null) data['syncEnabled'] = syncEnabled;
      if (autoCreateEvents != null) data['autoCreateEvents'] = autoCreateEvents;
      if (reminderMinutes != null) data['reminderMinutes'] = reminderMinutes;

      await _dio.put('/calendar/settings', data: data);
      return true;
    } on DioException catch (e) {
      print('Error updating calendar settings: ${e.message}');
      return false;
    }
  }

  static Future<CalendarSyncResult?> syncCalendarNow() async {
    try {
      final response = await _dio.post('/calendar/sync');
      return CalendarSyncResult.fromJson(response.data);
    } on DioException catch (e) {
      print('Error syncing calendar: ${e.message}');
      return null;
    }
  }

  static Future<CalendarStats?> getCalendarStats() async {
    try {
      final response = await _dio.get('/calendar/stats');
      return CalendarStats.fromJson(response.data);
    } on DioException catch (e) {
      print('Error getting calendar stats: ${e.message}');
      return null;
    }
  }
}

class CalendarIntegrationData {
  final bool isConnected;
  final String? provider;
  final String? calendarName;
  final bool syncEnabled;
  final bool autoCreateEvents;
  final List<int> reminderMinutes;
  final DateTime? lastSyncAt;

  CalendarIntegrationData({
    required this.isConnected,
    this.provider,
    this.calendarName,
    required this.syncEnabled,
    required this.autoCreateEvents,
    required this.reminderMinutes,
    this.lastSyncAt,
  });

  factory CalendarIntegrationData.fromJson(Map<String, dynamic> json) {
    return CalendarIntegrationData(
      isConnected: json['isConnected'] ?? false,
      provider: json['provider'],
      calendarName: json['calendarName'],
      syncEnabled: json['syncEnabled'] ?? false,
      autoCreateEvents: json['autoCreateEvents'] ?? true,
      reminderMinutes: List<int>.from(json['reminderMinutes'] ?? [15, 60]),
      lastSyncAt: json['lastSyncAt'] != null 
          ? DateTime.parse(json['lastSyncAt']) 
          : null,
    );
  }
}

class CalendarSyncResult {
  final bool success;
  final int syncedCount;
  final List<String>? errors;

  CalendarSyncResult({
    required this.success,
    required this.syncedCount,
    this.errors,
  });

  factory CalendarSyncResult.fromJson(Map<String, dynamic> json) {
    return CalendarSyncResult(
      success: json['success'] ?? false,
      syncedCount: json['syncedCount'] ?? 0,
      errors: json['errors'] != null 
          ? List<String>.from(json['errors']) 
          : null,
    );
  }
}

class CalendarStats {
  final int totalSynced;
  final int pendingSync;
  final DateTime? lastSyncAt;

  CalendarStats({
    required this.totalSynced,
    required this.pendingSync,
    this.lastSyncAt,
  });

  factory CalendarStats.fromJson(Map<String, dynamic> json) {
    return CalendarStats(
      totalSynced: json['totalSynced'] ?? 0,
      pendingSync: json['pendingSync'] ?? 0,
      lastSyncAt: json['lastSyncAt'] != null 
          ? DateTime.parse(json['lastSyncAt']) 
          : null,
    );
  }
}