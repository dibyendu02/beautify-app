import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../api_client.dart';
import '../../config/app_config.dart';

class ChatApiService {
  final ApiClient _apiClient;
  IO.Socket? _socket;
  bool _isConnected = false;

  ChatApiService(this._apiClient);

  // Socket.io connection management
  Future<void> initializeSocket(String userId, String token) async {
    try {
      _socket = IO.io(
        AppConfig.webSocketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .setExtraHeaders({
              'Authorization': 'Bearer $token',
              'userId': userId,
            })
            .enableAutoConnect()
            .build(),
      );

      _socket!.onConnect((_) {
        _isConnected = true;
        print('Socket connected');
        _socket!.emit('user:online', {'userId': userId});
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        print('Socket disconnected');
      });

      _socket!.onError((error) {
        print('Socket error: $error');
      });
    } catch (e) {
      print('Failed to initialize socket: $e');
    }
  }

  void disconnectSocket() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket = null;
      _isConnected = false;
    }
  }

  bool get isConnected => _isConnected;

  // Listen to socket events
  void onMessageReceived(Function(Map<String, dynamic>) callback) {
    _socket?.on('message:received', (data) {
      callback(data);
    });
  }

  void onMessageSent(Function(Map<String, dynamic>) callback) {
    _socket?.on('message:sent', (data) {
      callback(data);
    });
  }

  void onTypingStart(Function(Map<String, dynamic>) callback) {
    _socket?.on('typing:start', (data) {
      callback(data);
    });
  }

  void onTypingStop(Function(Map<String, dynamic>) callback) {
    _socket?.on('typing:stop', (data) {
      callback(data);
    });
  }

  void onUserOnline(Function(Map<String, dynamic>) callback) {
    _socket?.on('user:online', (data) {
      callback(data);
    });
  }

  void onUserOffline(Function(Map<String, dynamic>) callback) {
    _socket?.on('user:offline', (data) {
      callback(data);
    });
  }

  void onConversationUpdated(Function(Map<String, dynamic>) callback) {
    _socket?.on('conversation:updated', (data) {
      callback(data);
    });
  }

  // Emit socket events
  void joinConversation(String conversationId) {
    _socket?.emit('conversation:join', {'conversationId': conversationId});
  }

  void leaveConversation(String conversationId) {
    _socket?.emit('conversation:leave', {'conversationId': conversationId});
  }

  void sendMessage({
    required String conversationId,
    required String content,
    String type = 'text',
    Map<String, dynamic>? metadata,
  }) {
    _socket?.emit('message:send', {
      'conversationId': conversationId,
      'content': content,
      'type': type,
      if (metadata != null) 'metadata': metadata,
    });
  }

  void startTyping(String conversationId) {
    _socket?.emit('typing:start', {'conversationId': conversationId});
  }

  void stopTyping(String conversationId) {
    _socket?.emit('typing:stop', {'conversationId': conversationId});
  }

  void markMessageAsRead(String messageId, String conversationId) {
    _socket?.emit('message:read', {
      'messageId': messageId,
      'conversationId': conversationId,
    });
  }

  // REST API methods for chat functionality

  // Get user conversations
  Future<Map<String, dynamic>> getConversations({
    int page = 1,
    int limit = 20,
    String? search,
    bool? hasUnread,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null) 'search': search,
      if (hasUnread != null) 'hasUnread': hasUnread,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/conversations',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get conversation by ID
  Future<Map<String, dynamic>> getConversationById(String conversationId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/conversations/$conversationId',
    );

    return response.data!;
  }

  // Create new conversation
  Future<Map<String, dynamic>> createConversation({
    required String participantId,
    String? title,
    String? type = 'direct', // 'direct', 'group', 'support'
    List<String>? additionalParticipants,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/chat/conversations',
      data: {
        'participantId': participantId,
        if (title != null) 'title': title,
        'type': type,
        if (additionalParticipants != null) 'additionalParticipants': additionalParticipants,
      },
    );

    return response.data!;
  }

  // Get messages in conversation
  Future<Map<String, dynamic>> getMessages(
    String conversationId, {
    int page = 1,
    int limit = 50,
    String? before,
    String? after,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (before != null) 'before': before,
      if (after != null) 'after': after,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/conversations/$conversationId/messages',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Send message via REST API (fallback)
  Future<Map<String, dynamic>> sendMessageRest({
    required String conversationId,
    required String content,
    String type = 'text',
    List<String>? attachments,
    String? replyToMessageId,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/chat/conversations/$conversationId/messages',
      data: {
        'content': content,
        'type': type,
        if (attachments != null) 'attachments': attachments,
        if (replyToMessageId != null) 'replyToMessageId': replyToMessageId,
        if (metadata != null) 'metadata': metadata,
      },
    );

    return response.data!;
  }

  // Update message
  Future<Map<String, dynamic>> updateMessage(
    String messageId, {
    String? content,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/chat/messages/$messageId',
      data: {
        if (content != null) 'content': content,
        if (metadata != null) 'metadata': metadata,
      },
    );

    return response.data!;
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    await _apiClient.delete('/chat/messages/$messageId');
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(
    String conversationId, {
    List<String>? messageIds,
  }) async {
    await _apiClient.post(
      '/chat/conversations/$conversationId/read',
      data: {
        if (messageIds != null) 'messageIds': messageIds,
      },
    );
  }

  // Upload chat attachment
  Future<Map<String, dynamic>> uploadChatAttachment(
    String filePath, {
    String? conversationId,
  }) async {
    final response = await _apiClient.upload<Map<String, dynamic>>(
      '/chat/upload',
      filePath,
      fileName: 'attachment',
      data: {
        if (conversationId != null) 'conversationId': conversationId,
      },
    );

    return response.data!;
  }

  // Get conversation participants
  Future<Map<String, dynamic>> getConversationParticipants(
    String conversationId,
  ) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/conversations/$conversationId/participants',
    );

    return response.data!;
  }

  // Add participant to conversation
  Future<void> addParticipant(
    String conversationId,
    String participantId,
  ) async {
    await _apiClient.post(
      '/chat/conversations/$conversationId/participants',
      data: {
        'participantId': participantId,
      },
    );
  }

  // Remove participant from conversation
  Future<void> removeParticipant(
    String conversationId,
    String participantId,
  ) async {
    await _apiClient.delete(
      '/chat/conversations/$conversationId/participants/$participantId',
    );
  }

  // Update conversation settings
  Future<Map<String, dynamic>> updateConversationSettings(
    String conversationId, {
    String? title,
    bool? muted,
    Map<String, dynamic>? preferences,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/chat/conversations/$conversationId/settings',
      data: {
        if (title != null) 'title': title,
        if (muted != null) 'muted': muted,
        if (preferences != null) 'preferences': preferences,
      },
    );

    return response.data!;
  }

  // Search messages
  Future<Map<String, dynamic>> searchMessages({
    required String query,
    String? conversationId,
    int page = 1,
    int limit = 20,
    String? type,
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, dynamic>{
      'query': query,
      'page': page,
      'limit': limit,
      if (conversationId != null) 'conversationId': conversationId,
      if (type != null) 'type': type,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
    };

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/search',
      queryParameters: queryParams,
    );

    return response.data!;
  }

  // Get unread message count
  Future<Map<String, dynamic>> getUnreadCount() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/unread-count',
    );

    return response.data!;
  }

  // Archive conversation
  Future<void> archiveConversation(String conversationId) async {
    await _apiClient.post('/chat/conversations/$conversationId/archive');
  }

  // Unarchive conversation
  Future<void> unarchiveConversation(String conversationId) async {
    await _apiClient.delete('/chat/conversations/$conversationId/archive');
  }

  // Block user
  Future<void> blockUser(String userId) async {
    await _apiClient.post('/chat/block/$userId');
  }

  // Unblock user
  Future<void> unblockUser(String userId) async {
    await _apiClient.delete('/chat/block/$userId');
  }

  // Get blocked users
  Future<Map<String, dynamic>> getBlockedUsers() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/chat/blocked-users',
    );

    return response.data!;
  }

  // Report conversation/message
  Future<void> reportContent({
    String? conversationId,
    String? messageId,
    required String reason,
    String? description,
  }) async {
    await _apiClient.post(
      '/chat/report',
      data: {
        if (conversationId != null) 'conversationId': conversationId,
        if (messageId != null) 'messageId': messageId,
        'reason': reason,
        if (description != null) 'description': description,
      },
    );
  }
}

// Provider for chat API service
final chatApiServiceProvider = Provider<ChatApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ChatApiService(apiClient);
});