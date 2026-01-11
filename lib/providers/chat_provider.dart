import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/chat_service.dart';
import '../models/chat/message.dart';
import '../models/chat/conversation.dart';
import '../models/chat/typing_indicator.dart' as typing_models;

// Chat service provider
final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService();
});

// Connection status provider
final chatConnectionProvider = StreamProvider<String>((ref) {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.connectionStatusStream;
});

// Conversations provider
final conversationsProvider = StateNotifierProvider<ConversationsNotifier, AsyncValue<List<Conversation>>>((ref) {
  return ConversationsNotifier(ref);
});

class ConversationsNotifier extends StateNotifier<AsyncValue<List<Conversation>>> {
  final Ref ref;
  late final ChatService _chatService;
  StreamSubscription? _conversationsSubscription;

  ConversationsNotifier(this.ref) : super(const AsyncValue.loading()) {
    _chatService = ref.read(chatServiceProvider);
    _init();
  }

  void _init() {
    // Listen to real-time conversation updates
    _conversationsSubscription = _chatService.conversationsStream.listen((conversations) {
      state = AsyncValue.data(conversations);
    });
    
    // Load initial conversations
    loadConversations();
  }

  Future<void> loadConversations({bool refresh = false}) async {
    if (refresh) {
      state = const AsyncValue.loading();
    }

    try {
      final conversations = await _chatService.getConversations();
      state = AsyncValue.data(conversations);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Conversation?> createConversation({
    required String otherUserId,
    String? initialMessage,
  }) async {
    try {
      return await _chatService.createConversation(
        otherUserId: otherUserId,
        initialMessage: initialMessage,
      );
    } catch (e) {
      debugPrint('Error creating conversation: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _conversationsSubscription?.cancel();
    super.dispose();
  }
}

// Messages provider for specific conversation
final messagesProvider = StateNotifierProvider.family<MessagesNotifier, AsyncValue<List<Message>>, String>((ref, conversationId) {
  return MessagesNotifier(ref, conversationId);
});

class MessagesNotifier extends StateNotifier<AsyncValue<List<Message>>> {
  final Ref ref;
  final String conversationId;
  late final ChatService _chatService;
  StreamSubscription? _messagesSubscription;
  StreamSubscription? _messageStatusSubscription;
  StreamSubscription? _reactionSubscription;
  List<Message> _messages = [];

  MessagesNotifier(this.ref, this.conversationId) : super(const AsyncValue.loading()) {
    _chatService = ref.read(chatServiceProvider);
    _init();
  }

  void _init() {
    // Listen to new messages
    _messagesSubscription = _chatService.messageStream
        .where((message) => message.conversationId == conversationId)
        .listen(_handleNewMessage);

    // Listen to message status updates
    _messageStatusSubscription = _chatService.messageStatusStream.listen((status) => _handleMessageStatus(status));

    // Listen to message reactions
    _reactionSubscription = _chatService.reactionStream.listen((reaction) => _handleMessageReaction(reaction));

    // Load initial messages
    loadMessages();
  }

  Future<void> loadMessages({bool refresh = false}) async {
    if (refresh) {
      state = const AsyncValue.loading();
    }

    try {
      final messages = await _chatService.getMessages(conversationId: conversationId);
      _messages = messages;
      state = AsyncValue.data(messages);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void _handleNewMessage(Message message) {
    if (message.conversationId == conversationId) {
      _messages = [message, ..._messages];
      state = AsyncValue.data(_messages);
    }
  }

  void _handleMessageStatus(typing_models.MessageStatusUpdate status) {
    final messageIndex = _messages.indexWhere((m) => m.id == status.messageId);
    if (messageIndex != -1) {
      // Convert typing_models.MessageStatus to MessageStatus
      MessageStatus messageStatus;
      switch (status.status) {
        case typing_models.MessageStatus.sending:
          messageStatus = MessageStatus.sending;
          break;
        case typing_models.MessageStatus.sent:
          messageStatus = MessageStatus.sent;
          break;
        case typing_models.MessageStatus.delivered:
          messageStatus = MessageStatus.delivered;
          break;
        case typing_models.MessageStatus.read:
          messageStatus = MessageStatus.read;
          break;
        case typing_models.MessageStatus.failed:
          messageStatus = MessageStatus.failed;
          break;
      }
      _messages[messageIndex] = _messages[messageIndex].copyWith(status: messageStatus);
      state = AsyncValue.data(_messages);
    }
  }

  void _handleMessageReaction(typing_models.MessageReaction reaction) {
    final messageIndex = _messages.indexWhere((m) => m.id == reaction.messageId);
    if (messageIndex != -1) {
      final message = _messages[messageIndex];
      
      // Convert typing_models.MessageReaction to MessageReaction for message.reactions
      final messageReaction = MessageReaction(
        id: '${reaction.messageId}_${reaction.userId}_${reaction.emoji}',
        messageId: reaction.messageId,
        userId: reaction.userId,
        userName: reaction.userName,
        emoji: reaction.emoji,
        timestamp: reaction.timestamp,
      );
      
      final existingReactionIndex = message.reactions.indexWhere(
        (r) => r.userId == reaction.userId && r.emoji == reaction.emoji,
      );

      List<MessageReaction> updatedReactions;
      if (existingReactionIndex != -1) {
        // Remove existing reaction
        updatedReactions = List.from(message.reactions)..removeAt(existingReactionIndex);
      } else {
        // Add new reaction
        updatedReactions = [...message.reactions, messageReaction];
      }

      _messages[messageIndex] = message.copyWith(reactions: updatedReactions);
      state = AsyncValue.data(_messages);
    }
  }

  Future<Message?> sendMessage({
    required String content,
    MessageType type = MessageType.text,
    String? replyToId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final message = await _chatService.sendMessage(
        conversationId: conversationId,
        content: content,
        type: type,
        replyToId: replyToId,
        metadata: metadata,
      );

      if (message != null) {
        _messages = [message, ..._messages];
        state = AsyncValue.data(_messages);
      }

      return message;
    } catch (e) {
      debugPrint('Error sending message: $e');
      return null;
    }
  }

  Future<bool> editMessage({
    required String messageId,
    required String newContent,
  }) async {
    return await _chatService.editMessage(
      messageId: messageId,
      newContent: newContent,
    );
  }

  Future<bool> deleteMessage({
    required String messageId,
    bool forEveryone = false,
  }) async {
    return await _chatService.deleteMessage(
      messageId: messageId,
      forEveryone: forEveryone,
    );
  }

  Future<bool> reactToMessage({
    required String messageId,
    required String emoji,
  }) async {
    return await _chatService.reactToMessage(
      messageId: messageId,
      emoji: emoji,
    );
  }

  Future<void> markAsRead(List<String> messageIds) async {
    await _chatService.markAsRead(
      conversationId: conversationId,
      messageIds: messageIds,
    );
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _messageStatusSubscription?.cancel();
    _reactionSubscription?.cancel();
    super.dispose();
  }
}

// Typing indicator provider
final typingIndicatorProvider = StateNotifierProvider.family<TypingIndicatorNotifier, List<typing_models.TypingIndicator>, String>((ref, conversationId) {
  return TypingIndicatorNotifier(ref, conversationId);
});

class TypingIndicatorNotifier extends StateNotifier<List<typing_models.TypingIndicator>> {
  final Ref ref;
  final String conversationId;
  late final ChatService _chatService;
  StreamSubscription? _typingSubscription;
  Timer? _typingTimer;

  TypingIndicatorNotifier(this.ref, this.conversationId) : super([]) {
    _chatService = ref.read(chatServiceProvider);
    _init();
  }

  void _init() {
    _typingSubscription = _chatService.typingStream
        .where((typing) => typing.conversationId == conversationId)
        .listen((typing) => _handleTypingIndicator(typing));
  }

  void _handleTypingIndicator(typing_models.TypingIndicator typing) {
    final currentUserId = _chatService.currentUserId;
    if (typing.userId == currentUserId) return; // Don't show our own typing

    if (typing.isTyping) {
      // Add or update typing indicator
      final existingIndex = state.indexWhere((t) => t.userId == typing.userId);
      if (existingIndex != -1) {
        state[existingIndex] = typing;
      } else {
        state = [...state, typing];
      }
    } else {
      // Remove typing indicator
      state = state.where((t) => t.userId != typing.userId).toList();
    }
  }

  void sendTypingIndicator(bool isTyping) {
    _chatService.sendTypingIndicator(conversationId, isTyping);
    
    // Auto-stop typing after 3 seconds
    if (isTyping) {
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 3), () {
        _chatService.sendTypingIndicator(conversationId, false);
      });
    }
  }

  @override
  void dispose() {
    _typingSubscription?.cancel();
    _typingTimer?.cancel();
    super.dispose();
  }
}

// File upload provider
final fileUploadProvider = StateNotifierProvider<FileUploadNotifier, Map<String, double>>((ref) {
  return FileUploadNotifier(ref);
});

class FileUploadNotifier extends StateNotifier<Map<String, double>> {
  final Ref ref;
  late final ChatService _chatService;

  FileUploadNotifier(this.ref) : super({}) {
    _chatService = ref.read(chatServiceProvider);
  }

  Future<String?> uploadFile({
    required File file,
    required String conversationId,
  }) async {
    final fileId = '${file.path}_${DateTime.now().millisecondsSinceEpoch}';
    
    try {
      state = {...state, fileId: 0.0};

      final fileUrl = await _chatService.uploadFile(
        file: file,
        conversationId: conversationId,
        onProgress: (progress) {
          state = {...state, fileId: progress};
        },
      );

      // Remove from progress tracking
      final newState = Map<String, double>.from(state);
      newState.remove(fileId);
      state = newState;

      return fileUrl;
    } catch (e) {
      // Remove from progress tracking on error
      final newState = Map<String, double>.from(state);
      newState.remove(fileId);
      state = newState;
      
      debugPrint('Error uploading file: $e');
      return null;
    }
  }
}

// Bulk messaging provider (for merchants)
final bulkMessagingProvider = StateNotifierProvider<BulkMessagingNotifier, AsyncValue<bool>>((ref) {
  return BulkMessagingNotifier(ref);
});

class BulkMessagingNotifier extends StateNotifier<AsyncValue<bool>> {
  final Ref ref;
  late final ChatService _chatService;

  BulkMessagingNotifier(this.ref) : super(const AsyncValue.data(false)) {
    _chatService = ref.read(chatServiceProvider);
  }

  Future<bool> sendBulkMessage({
    required List<String> customerIds,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    state = const AsyncValue.loading();

    try {
      final success = await _chatService.bulkSendMessage(
        customerIds: customerIds,
        content: content,
        type: type,
      );
      
      state = AsyncValue.data(success);
      return success;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return false;
    }
  }
}