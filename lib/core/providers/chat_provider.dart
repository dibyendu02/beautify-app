import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/services/chat_api_service.dart';
import '../auth/auth_service.dart';

// Chat state management
class ChatState {
  final List<Map<String, dynamic>> conversations;
  final Map<String, List<Map<String, dynamic>>> messages;
  final Map<String, bool> typingUsers;
  final Map<String, bool> onlineUsers;
  final bool isConnected;
  final int unreadCount;

  ChatState({
    this.conversations = const [],
    this.messages = const {},
    this.typingUsers = const {},
    this.onlineUsers = const {},
    this.isConnected = false,
    this.unreadCount = 0,
  });

  ChatState copyWith({
    List<Map<String, dynamic>>? conversations,
    Map<String, List<Map<String, dynamic>>>? messages,
    Map<String, bool>? typingUsers,
    Map<String, bool>? onlineUsers,
    bool? isConnected,
    int? unreadCount,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      typingUsers: typingUsers ?? this.typingUsers,
      onlineUsers: onlineUsers ?? this.onlineUsers,
      isConnected: isConnected ?? this.isConnected,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

// Chat notifier for real-time updates
class ChatNotifier extends StateNotifier<ChatState> {
  final ChatApiService _chatService;
  final Ref _ref;

  ChatNotifier(this._chatService, this._ref) : super(ChatState()) {
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // Get current user and initialize socket connection
    final authState = _ref.read(authStateProvider);
    final user = authState.value;
    
    if (user != null) {
      // Initialize socket connection
      // Note: We'll need to get the auth token
      await _initializeSocket(user.id);
      
      // Load initial conversations
      await loadConversations();
      
      // Load unread count
      await loadUnreadCount();
    }
  }

  Future<void> _initializeSocket(String userId) async {
    try {
      // Get auth token (this would need to be implemented in auth service)
      const token = 'dummy_token'; // TODO: Get real token from auth service
      
      await _chatService.initializeSocket(userId, token);
      
      // Set up event listeners
      _chatService.onMessageReceived((data) {
        _handleMessageReceived(data);
      });

      _chatService.onMessageSent((data) {
        _handleMessageSent(data);
      });

      _chatService.onTypingStart((data) {
        _handleTypingStart(data);
      });

      _chatService.onTypingStop((data) {
        _handleTypingStop(data);
      });

      _chatService.onUserOnline((data) {
        _handleUserOnline(data);
      });

      _chatService.onUserOffline((data) {
        _handleUserOffline(data);
      });

      _chatService.onConversationUpdated((data) {
        _handleConversationUpdated(data);
      });

      state = state.copyWith(isConnected: true);
    } catch (e) {
      print('Failed to initialize chat socket: $e');
    }
  }

  // Load conversations from API
  Future<void> loadConversations({
    int page = 1,
    int limit = 20,
    String? search,
    bool? hasUnread,
  }) async {
    try {
      final result = await _chatService.getConversations(
        page: page,
        limit: limit,
        search: search,
        hasUnread: hasUnread,
      );

      final conversations = List<Map<String, dynamic>>.from(
        result['conversations'] ?? [],
      );

      state = state.copyWith(conversations: conversations);
    } catch (e) {
      print('Failed to load conversations: $e');
    }
  }

  // Load messages for a conversation
  Future<void> loadMessages(
    String conversationId, {
    int page = 1,
    int limit = 50,
    String? before,
    String? after,
  }) async {
    try {
      final result = await _chatService.getMessages(
        conversationId,
        page: page,
        limit: limit,
        before: before,
        after: after,
      );

      final messages = List<Map<String, dynamic>>.from(
        result['messages'] ?? [],
      );

      final currentMessages = Map<String, List<Map<String, dynamic>>>.from(state.messages);
      currentMessages[conversationId] = messages;

      state = state.copyWith(messages: currentMessages);
    } catch (e) {
      print('Failed to load messages: $e');
    }
  }

  // Send message
  Future<void> sendMessage({
    required String conversationId,
    required String content,
    String type = 'text',
    List<String>? attachments,
    String? replyToMessageId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Try real-time first
      if (_chatService.isConnected) {
        _chatService.sendMessage(
          conversationId: conversationId,
          content: content,
          type: type,
          metadata: metadata,
        );
      } else {
        // Fallback to REST API
        final message = await _chatService.sendMessageRest(
          conversationId: conversationId,
          content: content,
          type: type,
          attachments: attachments,
          replyToMessageId: replyToMessageId,
          metadata: metadata,
        );

        // Add message to local state
        _addMessageToState(conversationId, message);
      }
    } catch (e) {
      print('Failed to send message: $e');
    }
  }

  // Create conversation
  Future<String?> createConversation({
    required String participantId,
    String? title,
    String? type = 'direct',
    List<String>? additionalParticipants,
  }) async {
    try {
      final result = await _chatService.createConversation(
        participantId: participantId,
        title: title,
        type: type,
        additionalParticipants: additionalParticipants,
      );

      final conversation = result['conversation'];
      if (conversation != null) {
        // Add to conversations list
        final currentConversations = List<Map<String, dynamic>>.from(state.conversations);
        currentConversations.insert(0, conversation);
        state = state.copyWith(conversations: currentConversations);

        return conversation['id'];
      }
    } catch (e) {
      print('Failed to create conversation: $e');
    }
    return null;
  }

  // Join conversation
  void joinConversation(String conversationId) {
    if (_chatService.isConnected) {
      _chatService.joinConversation(conversationId);
    }
  }

  // Leave conversation
  void leaveConversation(String conversationId) {
    if (_chatService.isConnected) {
      _chatService.leaveConversation(conversationId);
    }
  }

  // Start typing
  void startTyping(String conversationId) {
    if (_chatService.isConnected) {
      _chatService.startTyping(conversationId);
    }
  }

  // Stop typing
  void stopTyping(String conversationId) {
    if (_chatService.isConnected) {
      _chatService.stopTyping(conversationId);
    }
  }

  // Mark messages as read
  Future<void> markAsRead(String conversationId, {List<String>? messageIds}) async {
    try {
      await _chatService.markMessagesAsRead(conversationId, messageIds: messageIds);
      
      // Update local state to mark messages as read
      // TODO: Implement local state update for read status
    } catch (e) {
      print('Failed to mark messages as read: $e');
    }
  }

  // Upload attachment
  Future<Map<String, dynamic>?> uploadAttachment(
    String filePath, {
    String? conversationId,
  }) async {
    try {
      return await _chatService.uploadChatAttachment(
        filePath,
        conversationId: conversationId,
      );
    } catch (e) {
      print('Failed to upload attachment: $e');
      return null;
    }
  }

  // Search messages
  Future<List<Map<String, dynamic>>> searchMessages({
    required String query,
    String? conversationId,
    int page = 1,
    int limit = 20,
    String? type,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final result = await _chatService.searchMessages(
        query: query,
        conversationId: conversationId,
        page: page,
        limit: limit,
        type: type,
        startDate: startDate,
        endDate: endDate,
      );

      return List<Map<String, dynamic>>.from(result['messages'] ?? []);
    } catch (e) {
      print('Failed to search messages: $e');
      return [];
    }
  }

  // Load unread count
  Future<void> loadUnreadCount() async {
    try {
      final result = await _chatService.getUnreadCount();
      final count = result['unreadCount'] ?? 0;
      state = state.copyWith(unreadCount: count);
    } catch (e) {
      print('Failed to load unread count: $e');
    }
  }

  // Event handlers
  void _handleMessageReceived(Map<String, dynamic> data) {
    final conversationId = data['conversationId'];
    final message = data['message'];
    
    if (conversationId != null && message != null) {
      _addMessageToState(conversationId, message);
      
      // Update unread count
      state = state.copyWith(unreadCount: state.unreadCount + 1);
    }
  }

  void _handleMessageSent(Map<String, dynamic> data) {
    final conversationId = data['conversationId'];
    final message = data['message'];
    
    if (conversationId != null && message != null) {
      _addMessageToState(conversationId, message);
    }
  }

  void _handleTypingStart(Map<String, dynamic> data) {
    final userId = data['userId'];
    if (userId != null) {
      final currentTyping = Map<String, bool>.from(state.typingUsers);
      currentTyping[userId] = true;
      state = state.copyWith(typingUsers: currentTyping);
    }
  }

  void _handleTypingStop(Map<String, dynamic> data) {
    final userId = data['userId'];
    if (userId != null) {
      final currentTyping = Map<String, bool>.from(state.typingUsers);
      currentTyping[userId] = false;
      state = state.copyWith(typingUsers: currentTyping);
    }
  }

  void _handleUserOnline(Map<String, dynamic> data) {
    final userId = data['userId'];
    if (userId != null) {
      final currentOnline = Map<String, bool>.from(state.onlineUsers);
      currentOnline[userId] = true;
      state = state.copyWith(onlineUsers: currentOnline);
    }
  }

  void _handleUserOffline(Map<String, dynamic> data) {
    final userId = data['userId'];
    if (userId != null) {
      final currentOnline = Map<String, bool>.from(state.onlineUsers);
      currentOnline[userId] = false;
      state = state.copyWith(onlineUsers: currentOnline);
    }
  }

  void _handleConversationUpdated(Map<String, dynamic> data) {
    final conversation = data['conversation'];
    if (conversation != null) {
      // Update conversation in list
      final currentConversations = List<Map<String, dynamic>>.from(state.conversations);
      final index = currentConversations.indexWhere((c) => c['id'] == conversation['id']);
      
      if (index >= 0) {
        currentConversations[index] = conversation;
        state = state.copyWith(conversations: currentConversations);
      }
    }
  }

  void _addMessageToState(String conversationId, Map<String, dynamic> message) {
    final currentMessages = Map<String, List<Map<String, dynamic>>>.from(state.messages);
    final conversationMessages = List<Map<String, dynamic>>.from(
      currentMessages[conversationId] ?? [],
    );
    
    // Add message if not already exists
    final messageExists = conversationMessages.any((m) => m['id'] == message['id']);
    if (!messageExists) {
      conversationMessages.add(message);
      // Sort by timestamp
      conversationMessages.sort((a, b) {
        final aTime = DateTime.parse(a['createdAt'] ?? '');
        final bTime = DateTime.parse(b['createdAt'] ?? '');
        return aTime.compareTo(bTime);
      });
    }
    
    currentMessages[conversationId] = conversationMessages;
    state = state.copyWith(messages: currentMessages);
  }

  @override
  void dispose() {
    _chatService.disconnectSocket();
    super.dispose();
  }
}

// Providers
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final chatService = ref.watch(chatApiServiceProvider);
  return ChatNotifier(chatService, ref);
});

// Individual conversation provider
final conversationProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, conversationId) async {
  final chatService = ref.watch(chatApiServiceProvider);
  return await chatService.getConversationById(conversationId);
});

// Conversation messages provider
final conversationMessagesProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, conversationId) async {
  final chatService = ref.watch(chatApiServiceProvider);
  final result = await chatService.getMessages(conversationId);
  return List<Map<String, dynamic>>.from(result['messages'] ?? []);
});