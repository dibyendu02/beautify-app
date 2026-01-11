import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/chat_provider.dart';
import '../../models/chat/message.dart';

class BulkMessagingScreen extends ConsumerStatefulWidget {
  const BulkMessagingScreen({super.key});

  @override
  ConsumerState<BulkMessagingScreen> createState() => _BulkMessagingScreenState();
}

class _BulkMessagingScreenState extends ConsumerState<BulkMessagingScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final Set<String> _selectedCustomers = {};
  late TabController _tabController;
  MessageType _selectedMessageType = MessageType.text;

  // Mock customer data
  final List<Map<String, dynamic>> _allCustomers = [
    {
      'id': '1',
      'name': 'Emma Wilson',
      'email': 'emma@example.com',
      'avatar': 'https://images.unsplash.com/photo-1494790108755-2616b612b194?w=100',
      'lastVisit': DateTime.now().subtract(const Duration(days: 2)),
      'totalBookings': 8,
      'isRegular': true,
    },
    {
      'id': '2',
      'name': 'Sarah Johnson',
      'email': 'sarah@example.com',
      'avatar': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
      'lastVisit': DateTime.now().subtract(const Duration(days: 7)),
      'totalBookings': 12,
      'isRegular': true,
    },
    {
      'id': '3',
      'name': 'Jessica Brown',
      'email': 'jessica@example.com',
      'avatar': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100',
      'lastVisit': DateTime.now().subtract(const Duration(days: 1)),
      'totalBookings': 3,
      'isRegular': false,
    },
    {
      'id': '4',
      'name': 'Maria Garcia',
      'email': 'maria@example.com',
      'avatar': 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=100',
      'lastVisit': DateTime.now().subtract(const Duration(days: 14)),
      'totalBookings': 6,
      'isRegular': true,
    },
    {
      'id': '5',
      'name': 'Ashley Davis',
      'email': 'ashley@example.com',
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=100',
      'lastVisit': DateTime.now().subtract(const Duration(days: 30)),
      'totalBookings': 2,
      'isRegular': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _regularCustomers =>
      _allCustomers.where((c) => c['isRegular'] as bool).toList();

  List<Map<String, dynamic>> get _recentCustomers => _allCustomers
      .where((c) => (c['lastVisit'] as DateTime).isAfter(
            DateTime.now().subtract(const Duration(days: 7)),
          ))
      .toList();

  List<Map<String, dynamic>> get _inactiveCustomers => _allCustomers
      .where((c) => (c['lastVisit'] as DateTime).isBefore(
            DateTime.now().subtract(const Duration(days: 30)),
          ))
      .toList();

  @override
  Widget build(BuildContext context) {
    final bulkMessagingState = ref.watch(bulkMessagingProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          'Bulk Messaging',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _selectedCustomers.isEmpty ? null : _sendBulkMessage,
            child: Text(
              'Send',
              style: TextStyle(
                color: _selectedCustomers.isEmpty
                    ? Colors.grey
                    : Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: Theme.of(context).primaryColor,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('All'),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_allCustomers.length}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Regular'),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_regularCustomers.length}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Recent'),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_recentCustomers.length}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Inactive'),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_inactiveCustomers.length}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Selection summary
          if (_selectedCustomers.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_selectedCustomers.length} customers selected',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedCustomers.clear();
                      });
                    },
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ),

          // Customer lists
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCustomerList(_allCustomers),
                _buildCustomerList(_regularCustomers),
                _buildCustomerList(_recentCustomers),
                _buildCustomerList(_inactiveCustomers),
              ],
            ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Message type selector
                  Row(
                    children: [
                      const Text(
                        'Message type:',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 16),
                      ChoiceChip(
                        label: const Text('Text'),
                        selected: _selectedMessageType == MessageType.text,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedMessageType = MessageType.text;
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Promotion'),
                        selected: false, // TODO: Add promotion message type
                        onSelected: (selected) {
                          // TODO: Handle promotion messages
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Quick message templates
                  Row(
                    children: [
                      const Text(
                        'Quick templates:',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildQuickTemplate('Thank you for your visit!'),
                              _buildQuickTemplate('We miss you! Book your next appointment.'),
                              _buildQuickTemplate('Special offer just for you!'),
                              _buildQuickTemplate('Don\'t forget your appointment tomorrow.'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Message input
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _messageController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Send button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedCustomers.isEmpty || _messageController.text.trim().isEmpty
                          ? null
                          : _sendBulkMessage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: bulkMessagingState.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Send to ${_selectedCustomers.length} customers',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerList(List<Map<String, dynamic>> customers) {
    if (customers.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No customers in this category',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Select all option
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Checkbox(
                value: customers.every((customer) => _selectedCustomers.contains(customer['id'])),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedCustomers.addAll(customers.map((c) => c['id'] as String));
                    } else {
                      for (final customer in customers) {
                        _selectedCustomers.remove(customer['id']);
                      }
                    }
                  });
                },
              ),
              const Text(
                'Select all',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        
        // Customer list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];
              final isSelected = _selectedCustomers.contains(customer['id']);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? Border.all(color: Theme.of(context).primaryColor, width: 2)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CheckboxListTile(
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedCustomers.add(customer['id']);
                      } else {
                        _selectedCustomers.remove(customer['id']);
                      }
                    });
                  },
                  secondary: CircleAvatar(
                    backgroundImage: NetworkImage(customer['avatar']),
                    backgroundColor: Colors.grey[200],
                  ),
                  title: Text(
                    customer['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer['email'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.event,
                            size: 12,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatLastVisit(customer['lastVisit'] as DateTime),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.bookmark,
                            size: 12,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${customer['totalBookings']} bookings',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickTemplate(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
        onPressed: () {
          _messageController.text = text;
        },
        backgroundColor: Colors.grey[100],
      ),
    );
  }

  String _formatLastVisit(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else {
      return '${(difference.inDays / 30).floor()} months ago';
    }
  }

  Future<void> _sendBulkMessage() async {
    if (_selectedCustomers.isEmpty || _messageController.text.trim().isEmpty) return;

    final bulkMessagingNotifier = ref.read(bulkMessagingProvider.notifier);
    final success = await bulkMessagingNotifier.sendBulkMessage(
      customerIds: _selectedCustomers.toList(),
      content: _messageController.text.trim(),
      type: _selectedMessageType,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Message sent to ${_selectedCustomers.length} customers'),
          backgroundColor: Colors.green,
        ),
      );
      
      setState(() {
        _selectedCustomers.clear();
        _messageController.clear();
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to send bulk message'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}