import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/merchant/chat_conversation_tile.dart';
import '../../widgets/merchant/chat_search_widget.dart';
import '../../core/auth/providers/user_provider.dart';
import '../../core/widgets/skeleton_components.dart';
import '../../core/widgets/empty_state_widget.dart';

class MerchantChatScreen extends ConsumerStatefulWidget {
  const MerchantChatScreen({super.key});

  @override
  ConsumerState<MerchantChatScreen> createState() => _MerchantChatScreenState();
}

class _MerchantChatScreenState extends ConsumerState<MerchantChatScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Mock chat data - would come from API
  final List<Map<String, dynamic>> _conversations = [
    {
      'id': '1',
      'customerName': 'Emma Wilson',
      'customerAvatar': 'https://images.unsplash.com/photo-1494790108755-2616b612b194?w=100',
      'lastMessage': 'Thank you for the amazing service! Can I book again next week?',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      'unreadCount': 2,
      'isOnline': true,
      'bookingId': 'BK001',
      'service': 'Hair Cut & Style',
    },
    {
      'id': '2',
      'customerName': 'Sarah Johnson',
      'customerAvatar': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
      'lastMessage': 'What time works best for you tomorrow?',
      'timestamp': DateTime.now().subtract(const Duration(hours: 1)),
      'unreadCount': 0,
      'isOnline': false,
      'bookingId': 'BK002',
      'service': 'Manicure & Pedicure',
    },
    {
      'id': '3',
      'customerName': 'Jessica Brown',
      'customerAvatar': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100',
      'lastMessage': 'Could you please reschedule my appointment?',
      'timestamp': DateTime.now().subtract(const Duration(hours: 3)),
      'unreadCount': 1,
      'isOnline': true,
      'bookingId': 'BK003',
      'service': 'Facial Treatment',
    },
    {
      'id': '4',
      'customerName': 'Maria Garcia',
      'customerAvatar': 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=100',
      'lastMessage': 'Looking forward to my appointment tomorrow!',
      'timestamp': DateTime.now().subtract(const Duration(days: 1)),
      'unreadCount': 0,
      'isOnline': false,
      'bookingId': 'BK004',
      'service': 'Hair Coloring',
    },
  ];

  List<Map<String, dynamic>> get _filteredConversations {
    if (!_isSearching || _searchController.text.isEmpty) {
      return _conversations;
    }
    
    return _conversations.where((conversation) {
      return conversation['customerName']
          .toLowerCase()
          .contains(_searchController.text.toLowerCase()) ||
          conversation['lastMessage']
          .toLowerCase()
          .contains(_searchController.text.toLowerCase()) ||
          conversation['service']
          .toLowerCase()
          .contains(_searchController.text.toLowerCase());
    }).toList();
  }

  List<Map<String, dynamic>> get _activeConversations {
    return _filteredConversations.where((conv) => conv['unreadCount'] > 0).toList();
  }

  List<Map<String, dynamic>> get _archivedConversations {
    return _filteredConversations.where((conv) => 
      conv['timestamp'].isBefore(DateTime.now().subtract(const Duration(days: 7)))
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider).user;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Messages',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${_activeConversations.length} active conversations',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                }
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'mark_all_read':
                  _markAllAsRead();
                  break;
                case 'settings':
                  context.go('/merchant/settings/chat');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mark_all_read',
                child: Row(
                  children: [
                    Icon(Icons.mark_chat_read),
                    SizedBox(width: 8),
                    Text('Mark all as read'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Chat settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: _isSearching
            ? PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ChatSearchWidget(
                    controller: _searchController,
                    onChanged: (value) => setState(() {}),
                  ),
                ),
              )
            : TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF8B5FBF),
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: const Color(0xFF8B5FBF),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('All'),
                        if (_filteredConversations.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_filteredConversations.length}',
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Active'),
                        if (_activeConversations.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8B5FBF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_activeConversations.length}',
                              style: const TextStyle(fontSize: 10, color: Colors.white),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Tab(text: 'Archived'),
                ],
              ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildConversationsList(_filteredConversations),
          _buildConversationsList(_activeConversations),
          _buildConversationsList(_archivedConversations),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewChatDialog(),
        backgroundColor: const Color(0xFF8B5FBF),
        icon: const Icon(Icons.chat_bubble_outline),
        label: const Text('New Chat'),
      ),
    );
  }

  Widget _buildConversationsList(List<Map<String, dynamic>> conversations) {
    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No conversations yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start chatting with your customers',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: conversations.length,
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        return ChatConversationTile(
          customerName: conversation['customerName'],
          customerAvatar: conversation['customerAvatar'],
          lastMessage: conversation['lastMessage'],
          timestamp: conversation['timestamp'],
          unreadCount: conversation['unreadCount'],
          isOnline: conversation['isOnline'],
          service: conversation['service'],
          onTap: () => _openChat(conversation),
          onLongPress: () => _showConversationOptions(conversation),
        );
      },
    );
  }

  void _openChat(Map<String, dynamic> conversation) {
    context.go('/merchant/chat/${conversation['id']}', extra: conversation);
  }

  void _showConversationOptions(Map<String, dynamic> conversation) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.mark_chat_read),
              title: const Text('Mark as read'),
              onTap: () {
                Navigator.pop(context);
                _markAsRead(conversation['id']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Call customer'),
              onTap: () {
                Navigator.pop(context);
                _callCustomer(conversation);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Booking details'),
              onTap: () {
                Navigator.pop(context);
                context.go('/merchant/bookings/${conversation['bookingId']}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: const Text('Archive'),
              onTap: () {
                Navigator.pop(context);
                _archiveConversation(conversation['id']);
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: Colors.red),
              title: const Text('Block customer', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _blockCustomer(conversation);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showNewChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start New Chat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search customer by name or email',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // Search customers
              },
            ),
            const SizedBox(height: 16),
            // Recent customers list would go here
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text('Search for customers to start a chat'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Start new chat
            },
            child: const Text('Start Chat'),
          ),
        ],
      ),
    );
  }

  void _markAllAsRead() {
    setState(() {
      for (var conversation in _conversations) {
        conversation['unreadCount'] = 0;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All messages marked as read')),
    );
  }

  void _markAsRead(String conversationId) {
    setState(() {
      final conversation = _conversations.firstWhere((c) => c['id'] == conversationId);
      conversation['unreadCount'] = 0;
    });
  }

  void _callCustomer(Map<String, dynamic> conversation) {
    // Implement phone call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling ${conversation['customerName']}...')),
    );
  }

  void _archiveConversation(String conversationId) {
    setState(() {
      final conversation = _conversations.firstWhere((c) => c['id'] == conversationId);
      conversation['timestamp'] = DateTime.now().subtract(const Duration(days: 8));
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Conversation archived')),
    );
  }

  void _blockCustomer(Map<String, dynamic> conversation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block Customer'),
        content: Text('Are you sure you want to block ${conversation['customerName']}? They will no longer be able to message you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              // Implement block functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${conversation['customerName']} has been blocked')),
              );
            },
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }
}