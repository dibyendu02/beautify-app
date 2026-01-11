import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MerchantCustomersScreen extends ConsumerStatefulWidget {
  const MerchantCustomersScreen({super.key});

  @override
  ConsumerState<MerchantCustomersScreen> createState() => _MerchantCustomersScreenState();
}

class _MerchantCustomersScreenState extends ConsumerState<MerchantCustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customers = _getMockCustomers();
    final filteredCustomers = _filterCustomers(customers);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        backgroundColor: const Color(0xFF8B5FBF),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              // Export customer data
            },
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filters
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search customers...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Filter chips
                Row(
                  children: [
                    'All',
                    'VIP',
                    'Regular',
                    'New',
                  ].map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFF8B5FBF).withValues(alpha: 0.2),
                        labelStyle: TextStyle(
                          color: isSelected 
                              ? const Color(0xFF8B5FBF)
                              : Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                        checkmarkColor: const Color(0xFF8B5FBF),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          
          // Customer list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredCustomers.length,
              itemBuilder: (context, index) {
                final customer = filteredCustomers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF8B5FBF).withValues(alpha: 0.1),
                        backgroundImage: customer.avatar != null 
                            ? NetworkImage(customer.avatar!)
                            : null,
                        child: customer.avatar == null
                            ? Text(
                                customer.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF8B5FBF),
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      
                      // Customer info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  customer.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                if (customer.isVip) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.amber,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'VIP',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              customer.email,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone,
                                  size: 14,
                                  color: Colors.grey[500],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  customer.phone,
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.grey[500],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${customer.totalBookings} bookings',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // Actions
                      Column(
                        children: [
                          Text(
                            '\$${customer.totalSpent.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF8B5FBF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber[600],
                              ),
                              const SizedBox(width: 2),
                              Text(
                                customer.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => _showCustomerDetails(customer),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Customer> _getMockCustomers() {
    return [
      const Customer(
        id: '1',
        name: 'Sarah Johnson',
        email: 'sarah@email.com',
        phone: '+1234567890',
        totalBookings: 15,
        totalSpent: 1250.0,
        rating: 4.8,
        isVip: true,
        avatar: null,
      ),
      const Customer(
        id: '2',
        name: 'Emma Davis',
        email: 'emma@email.com',
        phone: '+1234567891',
        totalBookings: 8,
        totalSpent: 650.0,
        rating: 4.5,
        isVip: false,
        avatar: null,
      ),
      const Customer(
        id: '3',
        name: 'Michael Brown',
        email: 'michael@email.com',
        phone: '+1234567892',
        totalBookings: 23,
        totalSpent: 2100.0,
        rating: 4.9,
        isVip: true,
        avatar: null,
      ),
      const Customer(
        id: '4',
        name: 'Lisa Wilson',
        email: 'lisa@email.com',
        phone: '+1234567893',
        totalBookings: 3,
        totalSpent: 180.0,
        rating: 4.2,
        isVip: false,
        avatar: null,
      ),
      const Customer(
        id: '5',
        name: 'James Miller',
        email: 'james@email.com',
        phone: '+1234567894',
        totalBookings: 12,
        totalSpent: 890.0,
        rating: 4.6,
        isVip: false,
        avatar: null,
      ),
    ];
  }

  List<Customer> _filterCustomers(List<Customer> customers) {
    var filtered = customers;
    
    // Filter by type
    switch (_selectedFilter) {
      case 'VIP':
        filtered = filtered.where((c) => c.isVip).toList();
        break;
      case 'Regular':
        filtered = filtered.where((c) => !c.isVip && c.totalBookings >= 5).toList();
        break;
      case 'New':
        filtered = filtered.where((c) => c.totalBookings < 5).toList();
        break;
    }
    
    // Filter by search query
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((c) =>
          c.name.toLowerCase().contains(query) ||
          c.email.toLowerCase().contains(query) ||
          c.phone.contains(query)).toList();
    }
    
    return filtered;
  }

  void _showCustomerDetails(Customer customer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CustomerDetailsModal(customer: customer),
    );
  }
}

class Customer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final int totalBookings;
  final double totalSpent;
  final double rating;
  final bool isVip;
  final String? avatar;

  const Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.totalBookings,
    required this.totalSpent,
    required this.rating,
    required this.isVip,
    this.avatar,
  });
}

class CustomerDetailsModal extends StatelessWidget {
  final Customer customer;

  const CustomerDetailsModal({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  customer.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Customer details would go here
            const Expanded(
              child: Center(
                child: Text(
                  'Customer Details\n(To be implemented)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}