import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:uuid/uuid.dart';

import '../../../core/app_export.dart';
import '../../../core/models/server_config.dart';
import '../../../core/services/server_management_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

class ServerManagementWidget extends StatefulWidget {
  const ServerManagementWidget({super.key});

  @override
  State<ServerManagementWidget> createState() => _ServerManagementWidgetState();
}

class _ServerManagementWidgetState extends State<ServerManagementWidget> {
  final ServerManagementService _serverService = ServerManagementService.instance;
  Map<String, dynamic> _statistics = {};

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  void _loadStatistics() {
    setState(() {
      _statistics = _serverService.statistics;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CustomIconWidget(
                iconName: 'dns',
                color: theme.colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'Server Management',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _showAddServerDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Server'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),

          // Statistics
          _buildStatistics(context),
          SizedBox(height: 3.h),

          // Server List
          _buildServerList(context),
        ],
      ),
    );
  }

  Widget _buildStatistics(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'analytics',
                color: theme.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Server Statistics',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  'Total Servers',
                  '${_statistics['totalServers'] ?? 0}',
                  'dns',
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  'Active',
                  '${_statistics['activeServers'] ?? 0}',
                  'check_circle',
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  'Connected',
                  '${_statistics['connectedServers'] ?? 0}',
                  'wifi',
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  'Requests Today',
                  '${_statistics['totalRequestsToday'] ?? 0}',
                  'trending_up',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, String iconName) {
    final theme = Theme.of(context);

    return Column(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: theme.colorScheme.primary,
          size: 16,
        ),
        SizedBox(height: 1.h),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildServerList(BuildContext context) {
    final theme = Theme.of(context);
    final servers = _serverService.servers;

    if (servers.isEmpty) {
      return _buildEmptyState(context);
    }

    return Column(
      children: [
        Text(
          'Registered Servers',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 2.h),
        ...servers.map((server) => _buildServerCard(context, server)),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'dns',
            color: theme.colorScheme.onSurfaceVariant,
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'No Servers Configured',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Add your first server to start receiving authentication requests.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2.h),
          ElevatedButton.icon(
            onPressed: _showAddServerDialog,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add First Server'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServerCard(BuildContext context, ServerConfig server) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(server.status).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Server Header
          Row(
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: _getStatusColor(server.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'dns',
                  color: _getStatusColor(server.status),
                  size: 20,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      server.baseUrl,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildStatusIndicator(server.status),
            ],
          ),
          SizedBox(height: 2.h),

          // Server Details
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  context,
                  'Webhook',
                  server.webhookUrl,
                  'webhook',
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildDetailItem(
                  context,
                  'Last Request',
                  server.lastRequestDisplay,
                  'schedule',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Server Stats
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  context,
                  'Requests',
                  '${server.requestCount}',
                  'trending_up',
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildDetailItem(
                  context,
                  'Status',
                  server.statusDisplayName,
                  'info',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _testConnection(server),
                  icon: const Icon(Icons.wifi, size: 16),
                  label: const Text('Test'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.primary,
                    side: BorderSide(color: theme.colorScheme.primary),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _testWebhook(server),
                  icon: const Icon(Icons.webhook, size: 16),
                  label: const Text('Webhook'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.secondary,
                    side: BorderSide(color: theme.colorScheme.secondary),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _editServer(server),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.tertiary,
                    side: BorderSide(color: theme.colorScheme.tertiary),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              IconButton(
                onPressed: () => _deleteServer(server),
                icon: const Icon(Icons.delete, size: 20),
                color: theme.colorScheme.error,
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.error.withValues(alpha: 0.1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(ServerStatus status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(status).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _getStatusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 1.w),
          Text(
            _getStatusText(status),
            style: TextStyle(
              color: _getStatusColor(status),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, String label, String value, String iconName) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: theme.colorScheme.onSurfaceVariant,
          size: 14,
        ),
        SizedBox(width: 1.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(ServerStatus status) {
    switch (status) {
      case ServerStatus.connected:
        return AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light);
      case ServerStatus.disconnected:
        return Colors.grey;
      case ServerStatus.error:
        return Theme.of(context).colorScheme.error;
      case ServerStatus.pending:
        return AppTheme.getWarningColor(Theme.of(context).brightness == Brightness.light);
    }
  }

  String _getStatusText(ServerStatus status) {
    switch (status) {
      case ServerStatus.connected:
        return 'ONLINE';
      case ServerStatus.disconnected:
        return 'OFFLINE';
      case ServerStatus.error:
        return 'ERROR';
      case ServerStatus.pending:
        return 'PENDING';
    }
  }

  void _showAddServerDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddServerDialog(
        onServerAdded: () {
          setState(() {
            _loadStatistics();
          });
        },
      ),
    );
  }

  Future<void> _testConnection(ServerConfig server) async {
    HapticFeedback.lightImpact();
    
    final success = await _serverService.testConnection(server.id);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
                ? 'Connection test successful' 
                : 'Connection test failed',
          ),
          backgroundColor: success 
              ? AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light)
              : Theme.of(context).colorScheme.error,
        ),
      );
      
      setState(() {
        _loadStatistics();
      });
    }
  }

  Future<void> _testWebhook(ServerConfig server) async {
    HapticFeedback.lightImpact();
    
    final success = await _serverService.testWebhook(server.id);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
                ? 'Webhook test successful' 
                : 'Webhook test failed',
          ),
          backgroundColor: success 
              ? AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light)
              : Theme.of(context).colorScheme.error,
        ),
      );
      
      setState(() {
        _loadStatistics();
      });
    }
  }

  void _editServer(ServerConfig server) {
    showDialog(
      context: context,
      builder: (context) => _AddServerDialog(
        existingServer: server,
        onServerAdded: () {
          setState(() {
            _loadStatistics();
          });
        },
      ),
    );
  }

  Future<void> _deleteServer(ServerConfig server) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Server'),
        content: Text('Are you sure you want to delete "${server.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _serverService.removeServer(server.id);
      setState(() {
        _loadStatistics();
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server "${server.name}" deleted'),
            backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
          ),
        );
      }
    }
  }
}

class _AddServerDialog extends StatefulWidget {
  final ServerConfig? existingServer;
  final VoidCallback onServerAdded;

  const _AddServerDialog({
    this.existingServer,
    required this.onServerAdded,
  });

  @override
  State<_AddServerDialog> createState() => _AddServerDialogState();
}

class _AddServerDialogState extends State<_AddServerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _apiKeyController = TextEditingController();
  final _webhookUrlController = TextEditingController();
  final _webhookSecretController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingServer != null) {
      final server = widget.existingServer!;
      _nameController.text = server.name;
      _baseUrlController.text = server.baseUrl;
      _apiKeyController.text = server.apiKey ?? '';
      _webhookUrlController.text = server.webhookUrl;
      _webhookSecretController.text = server.webhookSecret;
    } else {
      _webhookSecretController.text = _generateWebhookSecret();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _webhookUrlController.dispose();
    _webhookSecretController.dispose();
    super.dispose();
  }

  String _generateWebhookSecret() {
    return Uuid().v4().replaceAll('-', '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.existingServer != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Server' : 'Add New Server'),
      content: SizedBox(
        width: 80.w,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Server Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Server Name',
                    hintText: 'e.g., Production Server',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a server name';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 2.h),

                // Base URL
                TextFormField(
                  controller: _baseUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Base URL',
                    hintText: 'https://api.example.com',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a base URL';
                    }
                    final uri = Uri.tryParse(value);
                    if (uri == null || !uri.hasAbsolutePath) {
                      return 'Please enter a valid URL';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 2.h),

                // API Key
                TextFormField(
                  controller: _apiKeyController,
                  decoration: const InputDecoration(
                    labelText: 'API Key (Optional)',
                    hintText: 'Your server API key',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                SizedBox(height: 2.h),

                // Webhook URL
                TextFormField(
                  controller: _webhookUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Webhook URL',
                    hintText: 'https://your-app.com/webhooks/server/...',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a webhook URL';
                    }
                    final uri = Uri.tryParse(value);
                    if (uri == null || !uri.hasAbsolutePath) {
                      return 'Please enter a valid URL';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 2.h),

                // Webhook Secret
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _webhookSecretController,
                        decoration: const InputDecoration(
                          labelText: 'Webhook Secret',
                          hintText: 'Secret for webhook validation',
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a webhook secret';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 2.w),
                    IconButton(
                      onPressed: () {
                        _webhookSecretController.text = _generateWebhookSecret();
                      },
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Generate New Secret',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveServer,
          child: _isLoading 
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEditing ? 'Update' : 'Add'),
        ),
      ],
    );
  }

  Future<void> _saveServer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.existingServer != null) {
        // Update existing server
        final updatedServer = widget.existingServer!.copyWith(
          name: _nameController.text,
          baseUrl: _baseUrlController.text,
          apiKey: _apiKeyController.text.isEmpty ? null : _apiKeyController.text,
          webhookUrl: _webhookUrlController.text,
          webhookSecret: _webhookSecretController.text,
        );
        
        await ServerManagementService.instance.updateServer(updatedServer);
      } else {
        // Add new server
        await ServerManagementService.instance.addServer(
          name: _nameController.text,
          baseUrl: _baseUrlController.text,
          apiKey: _apiKeyController.text.isEmpty ? null : _apiKeyController.text,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onServerAdded();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingServer != null 
                  ? 'Server updated successfully' 
                  : 'Server added successfully',
            ),
            backgroundColor: AppTheme.getSuccessColor(Theme.of(context).brightness == Brightness.light),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
