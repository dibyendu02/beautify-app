import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';
import '../../services/calendar_service.dart';

class CalendarIntegrationScreen extends ConsumerStatefulWidget {
  const CalendarIntegrationScreen({super.key});

  @override
  ConsumerState<CalendarIntegrationScreen> createState() => _CalendarIntegrationScreenState();
}

class _CalendarIntegrationScreenState extends ConsumerState<CalendarIntegrationScreen> {
  bool _isLoading = false;
  CalendarIntegrationData? _integrationData;
  CalendarStats? _stats;

  @override
  void initState() {
    super.initState();
    CalendarService.initialize();
    _loadIntegrationData();
  }

  void _loadIntegrationData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final integration = await CalendarService.getCalendarIntegration();
      final stats = await CalendarService.getCalendarStats();
      
      setState(() {
        _integrationData = integration;
        _stats = stats;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load calendar data: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _connectGoogleCalendar() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get the OAuth URL first
      final authUrl = await CalendarService.getGoogleCalendarAuthUrl();
      
      if (authUrl != null) {
        // Launch the URL in browser for OAuth
        if (await canLaunchUrl(Uri.parse(authUrl))) {
          await launchUrl(Uri.parse(authUrl), mode: LaunchMode.externalApplication);
          
          // Show instructions to user
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please complete the authorization in your browser and return to the app'),
                duration: Duration(seconds: 5),
              ),
            );
          }
        }
      } else {
        throw Exception('Failed to get authorization URL');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to connect: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _disconnectCalendar() async {
    final confirmed = await _showDisconnectDialog();
    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await CalendarService.disconnectCalendar();
      
      if (success) {
        // Reload data to get updated status
        _loadIntegrationData();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Calendar disconnected'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        throw Exception('Failed to disconnect calendar');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to disconnect: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _syncNow() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await CalendarService.syncCalendarNow();
      
      if (result != null && result.success) {
        // Reload data to get updated stats
        _loadIntegrationData();
        
        if (mounted) {
          String message = 'Calendar synchronized successfully';
          if (result.syncedCount > 0) {
            message += ' (${result.syncedCount} items synced)';
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Sync failed');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync failed: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isConnected = _integrationData?.isConnected ?? false;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.language == 'Language' ? 'Calendar Integration' : 'Kalendri integratsioon',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF8B5FBF)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status card
                  _buildStatusCard(context, l10n, isConnected),
                  
                  const SizedBox(height: 24),
                  
                  if (isConnected) ...[
                    // Settings section
                    _buildSettingsSection(context, l10n),
                    
                    const SizedBox(height: 24),
                    
                    // Sync statistics
                    _buildSyncStatistics(context, l10n),
                    
                    const SizedBox(height: 24),
                    
                    // Actions section
                    _buildActionsSection(context, l10n),
                  ] else ...[
                    // Connect section
                    _buildConnectSection(context, l10n),
                  ],
                  
                  const SizedBox(height: 24),
                  
                  // Information section
                  _buildInformationSection(context, l10n),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusCard(BuildContext context, AppLocalizations l10n, bool isConnected) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isConnected ? Colors.green[100] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  isConnected ? Icons.calendar_today : Icons.calendar_today_outlined,
                  color: isConnected ? Colors.green[600] : Colors.grey[600],
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isConnected 
                          ? (l10n.language == 'Language' ? 'Connected' : 'Ühendatud')
                          : (l10n.language == 'Language' ? 'Not Connected' : 'Pole ühendatud'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isConnected ? Colors.green[700] : Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isConnected 
                          ? (_integrationData?.calendarName ?? 'Primary Calendar')
                          : (l10n.language == 'Language' ? 'Connect your calendar to sync appointments' : 'Ühenda oma kalendrit broneeringute sünkroniseerimiseks'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isConnected)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Google',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green[700],
                    ),
                  ),
                ),
            ],
          ),
          
          if (isConnected && _integrationData?.lastSyncAt != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.sync, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  '${l10n.language == 'Language' ? 'Last sync:' : 'Viimane sünkroniseerimine:'} ${_formatLastSync(_integrationData!.lastSyncAt!)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.language == 'Language' ? 'Sync Settings' : 'Sünkroniseerimise seaded',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Auto sync toggle
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.language == 'Language' ? 'Auto Sync' : 'Automaatne sünkroniseerimine',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.language == 'Language' 
                          ? 'Automatically sync new bookings'
                          : 'Sünkroniseeri uued broneeringud automaatselt',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _integrationData?.syncEnabled ?? false,
                onChanged: (value) async {
                  final success = await CalendarService.updateCalendarSettings(
                    syncEnabled: value,
                  );
                  if (success) {
                    setState(() {
                      _integrationData = CalendarIntegrationData(
                        isConnected: _integrationData?.isConnected ?? false,
                        provider: _integrationData?.provider,
                        calendarName: _integrationData?.calendarName,
                        syncEnabled: value,
                        autoCreateEvents: _integrationData?.autoCreateEvents ?? true,
                        reminderMinutes: _integrationData?.reminderMinutes ?? [15, 60],
                        lastSyncAt: _integrationData?.lastSyncAt,
                      );
                    });
                  }
                },
                activeThumbColor: const Color(0xFF8B5FBF),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Auto create events toggle
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.language == 'Language' ? 'Auto Create Events' : 'Loo sündmused automaatselt',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.language == 'Language' 
                          ? 'Create calendar events for new bookings'
                          : 'Loo kalendrisündmused uutele broneeringutele',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _integrationData?.autoCreateEvents ?? true,
                onChanged: (value) async {
                  final success = await CalendarService.updateCalendarSettings(
                    autoCreateEvents: value,
                  );
                  if (success) {
                    setState(() {
                      _integrationData = CalendarIntegrationData(
                        isConnected: _integrationData?.isConnected ?? false,
                        provider: _integrationData?.provider,
                        calendarName: _integrationData?.calendarName,
                        syncEnabled: _integrationData?.syncEnabled ?? false,
                        autoCreateEvents: value,
                        reminderMinutes: _integrationData?.reminderMinutes ?? [15, 60],
                        lastSyncAt: _integrationData?.lastSyncAt,
                      );
                    });
                  }
                },
                activeThumbColor: const Color(0xFF8B5FBF),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Reminder settings
          Text(
            l10n.language == 'Language' ? 'Reminders' : 'Meeldetuletused',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [15, 30, 60, 120].map((minutes) {
              final isSelected = (_integrationData?.reminderMinutes ?? []).contains(minutes);
              return GestureDetector(
                onTap: () async {
                  final currentReminders = List<int>.from(_integrationData?.reminderMinutes ?? []);
                  if (isSelected) {
                    currentReminders.remove(minutes);
                  } else {
                    currentReminders.add(minutes);
                  }
                  
                  final success = await CalendarService.updateCalendarSettings(
                    reminderMinutes: currentReminders,
                  );
                  if (success) {
                    setState(() {
                      _integrationData = CalendarIntegrationData(
                        isConnected: _integrationData?.isConnected ?? false,
                        provider: _integrationData?.provider,
                        calendarName: _integrationData?.calendarName,
                        syncEnabled: _integrationData?.syncEnabled ?? false,
                        autoCreateEvents: _integrationData?.autoCreateEvents ?? true,
                        reminderMinutes: currentReminders,
                        lastSyncAt: _integrationData?.lastSyncAt,
                      );
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF8B5FBF) : Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${minutes}m',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatistics(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.language == 'Language' ? 'Sync Statistics' : 'Sünkroniseerimise statistika',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  l10n.language == 'Language' ? 'Total Synced' : 'Kokku sünkroniseeritud',
                  '${_stats?.totalSynced ?? 0}',
                  Icons.sync,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  l10n.language == 'Language' ? 'Pending' : 'Ootel',
                  '${_stats?.pendingSync ?? 0}',
                  Icons.hourglass_empty,
                  Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _syncNow,
            icon: const Icon(Icons.sync),
            label: Text(l10n.language == 'Language' ? 'Sync Now' : 'Sünkroniseeri kohe'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5FBF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _disconnectCalendar,
            icon: const Icon(Icons.link_off),
            label: Text(l10n.language == 'Language' ? 'Disconnect' : 'Katkesta ühendus'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectSection(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_available,
            size: 60,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.language == 'Language' ? 'Connect Your Calendar' : 'Ühenda oma kalendrit',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.language == 'Language' 
                ? 'Sync your bookings with Google Calendar to manage your schedule seamlessly'
                : 'Sünkroniseeri oma broneeringud Google Kalendriga, et hallata oma ajagraafikut sujuvalt',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _connectGoogleCalendar,
              icon: const Icon(Icons.calendar_today),
              label: Text(l10n.language == 'Language' ? 'Connect Google Calendar' : 'Ühenda Google Kalendriga'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5FBF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSection(BuildContext context, AppLocalizations l10n) {
    final features = [
      l10n.language == 'Language' 
          ? 'Automatically create calendar events for bookings'
          : 'Loo kalendrisündmused broneeringutele automaatselt',
      l10n.language == 'Language' 
          ? 'Set custom reminders for appointments'
          : 'Määra kohandatud meeldetuletused kohtumistele',
      l10n.language == 'Language' 
          ? 'View availability directly in your calendar'
          : 'Vaata kättesaadavust otse oma kalendris',
      l10n.language == 'Language' 
          ? 'Share calendar with customers for scheduling'
          : 'Jaga kalendrit klientidega planeerimiseks',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[600]),
              const SizedBox(width: 8),
              Text(
                l10n.language == 'Language' ? 'Calendar Integration Benefits' : 'Kalendriintegratsiooni eelised',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...features.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check, color: Colors.blue[600], size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    feature,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  String _formatLastSync(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Future<bool> _showDisconnectDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.language == 'Language' ? 'Disconnect Calendar' : 'Katkesta kalendriühendus'),
        content: Text(
          l10n.language == 'Language' 
              ? 'Are you sure you want to disconnect your calendar? This will stop syncing future bookings.'
              : 'Kas olete kindel, et soovite kalendriühenduse katkestada? See peatab tulevaste broneeringute sünkroniseerimise.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.language == 'Language' ? 'Cancel' : 'Tühista',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.language == 'Language' ? 'Disconnect' : 'Katkesta',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }
}