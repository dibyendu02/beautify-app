import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:dio/dio.dart';
import '../models/chat/message.dart';
import '../models/chat/conversation.dart';
import '../models/chat/typing_indicator.dart' as typing_models;

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  io.Socket? _socket;
  final Dio _dio = Dio();
  
  // Stream controllers for real-time events
  final StreamController<Message> _messageController = StreamController.broadcast();
  final StreamController<List<Conversation>> _conversationsController = StreamController.broadcast();
  final StreamController<typing_models.TypingIndicator> _typingController = StreamController.broadcast();
  final StreamController<typing_models.MessageStatusUpdate> _messageStatusController = StreamController.broadcast();
  final StreamController<typing_models.MessageReaction> _reactionController = StreamController.broadcast();
  final StreamController<String> _connectionStatusController = StreamController.broadcast();

  // Stream getters
  Stream<Message> get messageStream => _messageController.stream;
  Stream<List<Conversation>> get conversationsStream => _conversationsController.stream;
  Stream<typing_models.TypingIndicator> get typingStream => _typingController.stream;
  Stream<typing_models.MessageStatusUpdate> get messageStatusStream => _messageStatusController.stream;
  Stream<typing_models.MessageReaction> get reactionStream => _reactionController.stream;
  Stream<String> get connectionStatusStream => _connectionStatusController.stream;

  String? _currentUserId;
  String? _currentUserType; // 'customer' or 'merchant'
  bool _isConnected = false;

  // Initialize chat service
  Future<void> initialize({
    required String userId,
    required String userType,
    required String authToken,
  }) async {
    _currentUserId = userId;
    _currentUserType = userType;
    
    // Configure Dio
    _dio.options.baseUrl = 'https://api.beautify.com/api/v1';
    _dio.options.headers['Authorization'] = 'Bearer $authToken';

    await _connectSocket(authToken);
  }

  // Connect to Socket.IO server
  Future<void> _connectSocket(String authToken) async {
    try {
      _socket = io.io('https://api.beautify.com', <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'auth': {
          'token': authToken,
          'userId': _currentUserId,
          'userType': _currentUserType,
        },
      });

      _socket!.onConnect((_) {
        _isConnected = true;
        _connectionStatusController.add('connected');
        debugPrint('Chat service connected');
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        _connectionStatusController.add('disconnected');
        debugPrint('Chat service disconnected');
      });

      _socket!.onConnectError((data) {
        _connectionStatusController.add('error');
        debugPrint('Chat connection error: $data');
      });

      // Message events
      _socket!.on('new_message', _handleNewMessage);
      _socket!.on('message_status_update', _handleMessageStatusUpdate);
      _socket!.on('message_reaction', _handleMessageReaction);
      _socket!.on('message_edited', _handleMessageEdited);
      _socket!.on('message_deleted', _handleMessageDeleted);

      // Typing events
      _socket!.on('user_typing', _handleUserTyping);
      _socket!.on('user_stopped_typing', _handleUserStoppedTyping);

      // Conversation events
      _socket!.on('conversation_updated', _handleConversationUpdated);

      _socket!.connect();
    } catch (e) {
      debugPrint('Error connecting to chat: $e');
      _connectionStatusController.add('error');
    }
  }

  // Send message
  Future<Message?> sendMessage({
    required String conversationId,
    required String content,
    MessageType type = MessageType.text,
    String? replyToId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final messageData = {
        'conversationId': conversationId,
        'content': content,
        'type': type.toString().split('.').last,
        'replyToId': replyToId,
        'metadata': metadata,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // Send via Socket.IO for real-time delivery
      if (_isConnected) {
        _socket!.emit('send_message', messageData);
      }

      // Also send via REST API for reliability
      final response = await _dio.post('/chat/messages', data: messageData);
      return Message.fromJson(response.data['message']);
    } catch (e) {
      debugPrint('Error sending message: $e');
      return null;
    }
  }

  // Edit message
  Future<bool> editMessage({
    required String messageId,
    required String newContent,
  }) async {
    try {
      _socket!.emit('edit_message', {
        'messageId': messageId,
        'content': newContent,
        'editedAt': DateTime.now().toIso8601String(),
      });

      await _dio.put('/chat/messages/$messageId', data: {
        'content': newContent,
      });
      return true;
    } catch (e) {
      debugPrint('Error editing message: $e');
      return false;
    }
  }

  // Delete message
  Future<bool> deleteMessage({
    required String messageId,
    bool forEveryone = false,
  }) async {
    try {
      _socket!.emit('delete_message', {
        'messageId': messageId,
        'forEveryone': forEveryone,
      });

      await _dio.delete('/chat/messages/$messageId', queryParameters: {
        'forEveryone': forEveryone,
      });
      return true;
    } catch (e) {
      debugPrint('Error deleting message: $e');
      return false;
    }
  }

  // Forward message
  Future<bool> forwardMessage({
    required String messageId,
    required List<String> conversationIds,
  }) async {
    try {
      for (final conversationId in conversationIds) {
        _socket!.emit('forward_message', {
          'messageId': messageId,
          'conversationId': conversationId,
        });
      }

      await _dio.post('/chat/messages/$messageId/forward', data: {
        'conversationIds': conversationIds,
      });
      return true;
    } catch (e) {
      debugPrint('Error forwarding message: $e');
      return false;
    }
  }

  // React to message
  Future<bool> reactToMessage({
    required String messageId,
    required String emoji,
  }) async {
    try {
      _socket!.emit('message_reaction', {
        'messageId': messageId,
        'emoji': emoji,
        'userId': _currentUserId,
      });

      await _dio.post('/chat/messages/$messageId/reactions', data: {
        'emoji': emoji,
      });
      return true;
    } catch (e) {
      debugPrint('Error reacting to message: $e');
      return false;
    }
  }

  // Send typing indicator
  void sendTypingIndicator(String conversationId, bool isTyping) {
    if (_isConnected) {
      _socket!.emit(isTyping ? 'start_typing' : 'stop_typing', {
        'conversationId': conversationId,
        'userId': _currentUserId,
      });
    }
  }

  // Upload file/media
  Future<String?> uploadFile({
    required File file,
    required String conversationId,
    Function(double)? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
        'conversationId': conversationId,
      });

      final response = await _dio.post(
        '/chat/upload',
        data: formData,
        onSendProgress: (sent, total) {
          if (onProgress != null) {
            onProgress(sent / total);
          }
        },
      );

      return response.data['fileUrl'];
    } catch (e) {
      debugPrint('Error uploading file: $e');
      return null;
    }
  }

  // Get conversations
  Future<List<Conversation>> getConversations({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get('/chat/conversations', queryParameters: {
        'page': page,
        'limit': limit,
      });

      final conversations = (response.data['conversations'] as List)
          .map((json) => Conversation.fromJson(json))
          .toList();

      _conversationsController.add(conversations);
      return conversations;
    } catch (e) {
      debugPrint('Error getting conversations: $e');
      return [];
    }
  }

  // Get messages for conversation
  Future<List<Message>> getMessages({
    required String conversationId,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get('/chat/conversations/$conversationId/messages', 
        queryParameters: {
          'page': page,
          'limit': limit,
        });

      return (response.data['messages'] as List)
          .map((json) => Message.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error getting messages: $e');
      return [];
    }
  }

  // Mark messages as read
  Future<void> markAsRead({
    required String conversationId,
    required List<String> messageIds,
  }) async {
    try {
      _socket!.emit('mark_as_read', {
        'conversationId': conversationId,
        'messageIds': messageIds,
        'userId': _currentUserId,
      });

      await _dio.post('/chat/conversations/$conversationId/mark-read', data: {
        'messageIds': messageIds,
      });
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  // Create new conversation
  Future<Conversation?> createConversation({
    required String otherUserId,
    String? initialMessage,
  }) async {
    try {
      final response = await _dio.post('/chat/conversations', data: {
        'otherUserId': otherUserId,
        'initialMessage': initialMessage,
      });

      return Conversation.fromJson(response.data['conversation']);
    } catch (e) {
      debugPrint('Error creating conversation: $e');
      return null;
    }
  }

  // Bulk send message (for merchants)
  Future<bool> bulkSendMessage({
    required List<String> customerIds,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    try {
      await _dio.post('/chat/bulk-send', data: {
        'customerIds': customerIds,
        'content': content,
        'type': type.toString().split('.').last,
      });
      return true;
    } catch (e) {
      debugPrint('Error sending bulk message: $e');
      return false;
    }
  }

  // Event handlers
  void _handleNewMessage(dynamic data) {
    try {
      final message = Message.fromJson(data);
      _messageController.add(message);
    } catch (e) {
      debugPrint('Error handling new message: $e');
    }
  }

  void _handleMessageStatusUpdate(dynamic data) {
    try {
      final status = typing_models.MessageStatusUpdate.fromJson(data);
      _messageStatusController.add(status);
    } catch (e) {
      debugPrint('Error handling message status: $e');
    }
  }

  void _handleMessageReaction(dynamic data) {
    try {
      final reaction = typing_models.MessageReaction.fromJson(data);
      _reactionController.add(reaction);
    } catch (e) {
      debugPrint('Error handling message reaction: $e');
    }
  }

  void _handleMessageEdited(dynamic data) {
    try {
      final message = Message.fromJson(data);
      _messageController.add(message);
    } catch (e) {
      debugPrint('Error handling edited message: $e');
    }
  }

  void _handleMessageDeleted(dynamic data) {
    try {
      final message = Message.fromJson(data);
      _messageController.add(message);
    } catch (e) {
      debugPrint('Error handling deleted message: $e');
    }
  }

  void _handleUserTyping(dynamic data) {
    try {
      final typing = typing_models.TypingIndicator.fromJson(data);
      _typingController.add(typing);
    } catch (e) {
      debugPrint('Error handling typing indicator: $e');
    }
  }

  void _handleUserStoppedTyping(dynamic data) {
    try {
      final typing = typing_models.TypingIndicator.fromJson(data);
      _typingController.add(typing);
    } catch (e) {
      debugPrint('Error handling stopped typing: $e');
    }
  }

  void _handleConversationUpdated(dynamic data) {
    try {
      Conversation.fromJson(data); // Parse to validate data format
      // Trigger conversations refresh by emitting current conversations with update
      getConversations();
    } catch (e) {
      debugPrint('Error handling conversation update: $e');
    }
  }

  // Cleanup
  void dispose() {
    _socket?.disconnect();
    _socket?.dispose();
    
    _messageController.close();
    _conversationsController.close();
    _typingController.close();
    _messageStatusController.close();
    _reactionController.close();
    _connectionStatusController.close();
  }

  // Connection status
  bool get isConnected => _isConnected;
  String? get currentUserId => _currentUserId;
  String? get currentUserType => _currentUserType;
}