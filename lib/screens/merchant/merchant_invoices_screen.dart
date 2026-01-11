import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/merchant/invoice_tile.dart';
import '../../widgets/merchant/invoice_stats_card.dart';

class MerchantInvoicesScreen extends ConsumerStatefulWidget {
  const MerchantInvoicesScreen({super.key});

  @override
  ConsumerState<MerchantInvoicesScreen> createState() => _MerchantInvoicesScreenState();
}

class _MerchantInvoicesScreenState extends ConsumerState<MerchantInvoicesScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Mock invoice data - would come from API
  final List<Map<String, dynamic>> _invoices = [
    {
      'id': 'INV-2024-001',
      'customerName': 'Emma Wilson',
      'customerEmail': 'emma@example.com',
      'amount': 150.00,
      'currency': 'USD',
      'status': 'paid',
      'paymentStatus': 'paid',
      'issueDate': DateTime.now().subtract(const Duration(days: 2)),
      'dueDate': DateTime.now().add(const Duration(days: 28)),
      'paidDate': DateTime.now().subtract(const Duration(days: 1)),
      'services': ['Hair Cut & Style', 'Hair Wash'],
      'bookingId': 'BK001',
    },
    {
      'id': 'INV-2024-002',
      'customerName': 'Sarah Johnson',
      'customerEmail': 'sarah@example.com',
      'amount': 85.00,
      'currency': 'USD',
      'status': 'sent',
      'paymentStatus': 'pending',
      'issueDate': DateTime.now().subtract(const Duration(days: 5)),
      'dueDate': DateTime.now().add(const Duration(days: 25)),
      'paidDate': null,
      'services': ['Manicure', 'Pedicure'],
      'bookingId': 'BK002',
    },
    {
      'id': 'INV-2024-003',
      'customerName': 'Jessica Brown',
      'customerEmail': 'jessica@example.com',
      'amount': 200.00,
      'currency': 'USD',
      'status': 'overdue',
      'paymentStatus': 'pending',
      'issueDate': DateTime.now().subtract(const Duration(days: 35)),
      'dueDate': DateTime.now().subtract(const Duration(days: 5)),
      'paidDate': null,
      'services': ['Facial Treatment', 'Eyebrow Shaping'],
      'bookingId': 'BK003',
    },
    {
      'id': 'INV-2024-004',
      'customerName': 'Maria Garcia',
      'customerEmail': 'maria@example.com',
      'amount': 275.00,
      'currency': 'USD',
      'status': 'draft',
      'paymentStatus': 'pending',
      'issueDate': DateTime.now(),
      'dueDate': DateTime.now().add(const Duration(days: 30)),
      'paidDate': null,
      'services': ['Hair Coloring', 'Hair Cut', 'Styling'],
      'bookingId': 'BK004',
    },
  ];

  // Calculate stats
  Map<String, dynamic> get _stats {
    final totalAmount = _invoices.fold<double>(0, (sum, inv) => sum + inv['amount']);
    final paidAmount = _invoices
        .where((inv) => inv['paymentStatus'] == 'paid')
        .fold<double>(0, (sum, inv) => sum + inv['amount']);
    final pendingAmount = _invoices
        .where((inv) => inv['paymentStatus'] == 'pending')
        .fold<double>(0, (sum, inv) => sum + inv['amount']);
    final overdueAmount = _invoices
        .where((inv) => inv['status'] == 'overdue')
        .fold<double>(0, (sum, inv) => sum + inv['amount']);

    return {
      'total': totalAmount,
      'paid': paidAmount,
      'pending': pendingAmount,
      'overdue': overdueAmount,
      'totalCount': _invoices.length,
      'paidCount': _invoices.where((inv) => inv['paymentStatus'] == 'paid').length,
      'pendingCount': _invoices.where((inv) => inv['paymentStatus'] == 'pending').length,
      'overdueCount': _invoices.where((inv) => inv['status'] == 'overdue').length,
    };
  }

  List<Map<String, dynamic>> get _filteredInvoices {
    var filtered = _invoices.where((invoice) {
      if (_isSearching && _searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        return invoice['id'].toLowerCase().contains(searchTerm) ||
               invoice['customerName'].toLowerCase().contains(searchTerm) ||
               invoice['customerEmail'].toLowerCase().contains(searchTerm);
      }
      return true;
    }).toList();

    switch (_selectedFilter) {
      case 'paid':
        return filtered.where((inv) => inv['paymentStatus'] == 'paid').toList();
      case 'pending':
        return filtered.where((inv) => inv['paymentStatus'] == 'pending' && inv['status'] != 'overdue').toList();
      case 'overdue':
        return filtered.where((inv) => inv['status'] == 'overdue').toList();
      case 'draft':
        return filtered.where((inv) => inv['status'] == 'draft').toList();
      default:
        return filtered;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          'Invoices',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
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
                case 'export':
                  _exportInvoices();
                  break;
                case 'templates':
                  context.go('/merchant/settings/invoice-templates');
                  break;
                case 'settings':
                  context.go('/merchant/settings/invoices');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Export invoices'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'templates',
                child: Row(
                  children: [
                    Icon(Icons.text_snippet),
                    SizedBox(width: 8),
                    Text('Invoice templates'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Invoice settings'),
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
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search invoices...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              )
            : TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: const Color(0xFF8B5FBF),
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: const Color(0xFF8B5FBF),
                onTap: (index) {
                  setState(() {
                    switch (index) {
                      case 0:
                        _selectedFilter = 'all';
                        break;
                      case 1:
                        _selectedFilter = 'pending';
                        break;
                      case 2:
                        _selectedFilter = 'paid';
                        break;
                      case 3:
                        _selectedFilter = 'overdue';
                        break;
                    }
                  });
                },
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
                            '${stats['totalCount']}',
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
                        const Text('Pending'),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${stats['pendingCount']}',
                            style: TextStyle(fontSize: 10, color: Colors.orange[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Paid'),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${stats['paidCount']}',
                            style: TextStyle(fontSize: 10, color: Colors.green[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Overdue'),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${stats['overdueCount']}',
                            style: TextStyle(fontSize: 10, color: Colors.red[700]),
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
          // Stats Cards
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: InvoiceStatsCard(
                    title: 'Total Amount',
                    amount: stats['total'],
                    color: Colors.blue,
                    icon: Icons.account_balance_wallet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InvoiceStatsCard(
                    title: 'Paid',
                    amount: stats['paid'],
                    color: Colors.green,
                    icon: Icons.check_circle,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: InvoiceStatsCard(
                    title: 'Pending',
                    amount: stats['pending'],
                    color: Colors.orange,
                    icon: Icons.pending,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InvoiceStatsCard(
                    title: 'Overdue',
                    amount: stats['overdue'],
                    color: Colors.red,
                    icon: Icons.warning,
                  ),
                ),
              ],
            ),
          ),
          
          // Invoices List
          Expanded(
            child: _buildInvoicesList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNewInvoice(),
        backgroundColor: const Color(0xFF8B5FBF),
        icon: const Icon(Icons.add),
        label: const Text('New Invoice'),
      ),
    );
  }

  Widget _buildInvoicesList() {
    final filteredInvoices = _filteredInvoices;

    if (filteredInvoices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No invoices found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first invoice',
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
      itemCount: filteredInvoices.length,
      itemBuilder: (context, index) {
        final invoice = filteredInvoices[index];
        return InvoiceTile(
          invoiceId: invoice['id'],
          customerName: invoice['customerName'],
          amount: invoice['amount'],
          currency: invoice['currency'],
          status: invoice['status'],
          paymentStatus: invoice['paymentStatus'],
          issueDate: invoice['issueDate'],
          dueDate: invoice['dueDate'],
          services: List<String>.from(invoice['services']),
          onTap: () => _viewInvoice(invoice),
          onLongPress: () => _showInvoiceOptions(invoice),
        );
      },
    );
  }

  void _viewInvoice(Map<String, dynamic> invoice) {
    context.go('/merchant/invoices/${invoice['id']}', extra: invoice);
  }

  void _showInvoiceOptions(Map<String, dynamic> invoice) {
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
              leading: const Icon(Icons.visibility),
              title: const Text('View invoice'),
              onTap: () {
                Navigator.pop(context);
                _viewInvoice(invoice);
              },
            ),
            if (invoice['status'] == 'draft') ...[
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit invoice'),
                onTap: () {
                  Navigator.pop(context);
                  _editInvoice(invoice);
                },
              ),
              ListTile(
                leading: const Icon(Icons.send),
                title: const Text('Send invoice'),
                onTap: () {
                  Navigator.pop(context);
                  _sendInvoice(invoice);
                },
              ),
            ],
            if (invoice['paymentStatus'] == 'pending' && invoice['status'] != 'draft') ...[
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Send reminder'),
                onTap: () {
                  Navigator.pop(context);
                  _sendReminder(invoice);
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Download PDF'),
              onTap: () {
                Navigator.pop(context);
                _downloadPDF(invoice);
              },
            ),
            if (invoice['paymentStatus'] == 'paid') ...[
              ListTile(
                leading: const Icon(Icons.money_off, color: Colors.red),
                title: const Text('Refund', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _processRefund(invoice);
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deleteInvoice(invoice);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _createNewInvoice() {
    context.go('/merchant/invoices/create');
  }

  void _editInvoice(Map<String, dynamic> invoice) {
    context.go('/merchant/invoices/${invoice['id']}/edit', extra: invoice);
  }

  void _sendInvoice(Map<String, dynamic> invoice) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Invoice'),
        content: Text('Send invoice ${invoice['id']} to ${invoice['customerName']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement send invoice logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Invoice ${invoice['id']} sent successfully')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _sendReminder(Map<String, dynamic> invoice) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reminder sent for invoice ${invoice['id']}')),
    );
  }

  void _downloadPDF(Map<String, dynamic> invoice) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloading invoice ${invoice['id']}...')),
    );
  }

  void _processRefund(Map<String, dynamic> invoice) {
    context.go('/merchant/invoices/${invoice['id']}/refund', extra: invoice);
  }

  void _deleteInvoice(Map<String, dynamic> invoice) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text('Are you sure you want to delete invoice ${invoice['id']}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              // Implement delete logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Invoice ${invoice['id']} deleted')),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _exportInvoices() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Invoices'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose export format:'),
            SizedBox(height: 16),
            // Export options would go here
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Invoices exported successfully')),
              );
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }
}