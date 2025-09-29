import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/server_config.dart';

class ServerManagementService {
  static ServerManagementService? _instance;
  static ServerManagementService get instance => _instance ??= ServerManagementService._();
  
  ServerManagementService._();

  List<ServerConfig> _servers = [];
  static const String _serversKey = 'servers_config';

  Future<void> initialize() async {
    await _loadServers();
  }

  Future<void> _loadServers() async {
    final prefs = await SharedPreferences.getInstance();
    final serversJson = prefs.getString(_serversKey);
    
    if (serversJson != null) {
      final List<dynamic> serversList = json.decode(serversJson);
      _servers = serversList
          .map((json) => ServerConfig.fromJson(json as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _saveServers() async {
    final prefs = await SharedPreferences.getInstance();
    final serversJson = json.encode(_servers.map((server) => server.toJson()).toList());
    await prefs.setString(_serversKey, serversJson);
  }

  Future<ServerConfig> addServer({
    required String name,
    required String baseUrl,
    String? apiKey,
    Map<String, String> customHeaders = const {},
    int timeoutSeconds = 30,
    int retryAttempts = 3,
  }) async {
    final server = ServerConfig.createNew(
      name: name,
      baseUrl: baseUrl,
      apiKey: apiKey,
    ).copyWith(
      customHeaders: customHeaders,
      timeoutSeconds: timeoutSeconds,
      retryAttempts: retryAttempts,
    );

    _servers.add(server);
    await _saveServers();
    
    // Test connection after adding
    await testConnection(server.id);
    
    return server;
  }

  Future<void> updateServer(ServerConfig updatedServer) async {
    final index = _servers.indexWhere((server) => server.id == updatedServer.id);
    if (index != -1) {
      _servers[index] = updatedServer;
      await _saveServers();
    }
  }

  Future<void> removeServer(String serverId) async {
    _servers.removeWhere((server) => server.id == serverId);
    await _saveServers();
  }

  Future<void> toggleServerActive(String serverId) async {
    final index = _servers.indexWhere((server) => server.id == serverId);
    if (index != -1) {
      _servers[index] = _servers[index].copyWith(
        isActive: !_servers[index].isActive,
      );
      await _saveServers();
    }
  }

  Future<bool> testConnection(String serverId) async {
    final server = getServer(serverId);
    if (server == null) return false;

    try {
      // Update status to pending
      await updateServer(server.copyWith(status: ServerStatus.pending));

      // Simulate connection test (in real app, this would make an HTTP request)
      await Future.delayed(const Duration(seconds: 2));

      // Simulate success/failure based on server configuration
      final isSuccess = server.baseUrl.isNotEmpty && 
                       server.baseUrl.startsWith('http') &&
                       (server.apiKey == null || server.apiKey!.isNotEmpty);

      await updateServer(server.copyWith(
        status: isSuccess ? ServerStatus.connected : ServerStatus.error,
        lastSync: DateTime.now(),
      ));

      return isSuccess;
    } catch (e) {
      await updateServer(server.copyWith(status: ServerStatus.error));
      return false;
    }
  }

  Future<bool> testWebhook(String serverId) async {
    final server = getServer(serverId);
    if (server == null) return false;

    try {
      // Simulate webhook test
      await Future.delayed(const Duration(seconds: 1));
      
      // In real app, this would send a test webhook to the server
      final isSuccess = server.webhookUrl.isNotEmpty && 
                       server.webhookUrl.startsWith('http');

      if (isSuccess) {
        await updateServer(server.copyWith(
          lastRequestTime: DateTime.now(),
          requestCount: server.requestCount + 1,
        ));
      }

      return isSuccess;
    } catch (e) {
      return false;
    }
  }

  List<ServerConfig> get servers => List.unmodifiable(_servers);
  List<ServerConfig> get activeServers => _servers.where((server) => server.isActive).toList();
  List<ServerConfig> get connectedServers => _servers.where((server) => server.status == ServerStatus.connected).toList();

  ServerConfig? getServer(String serverId) {
    try {
      return _servers.firstWhere((server) => server.id == serverId);
    } catch (e) {
      return null;
    }
  }

  int get totalServers => _servers.length;
  int get activeServersCount => activeServers.length;
  int get connectedServersCount => connectedServers.length;
  int get totalRequestsToday {
    final today = DateTime.now();
    return _servers.fold(0, (sum, server) {
      if (server.lastRequestTime != null && 
          server.lastRequestTime!.day == today.day &&
          server.lastRequestTime!.month == today.month &&
          server.lastRequestTime!.year == today.year) {
        return sum + server.requestCount;
      }
      return sum;
    });
  }

  Map<String, dynamic> get statistics {
    return {
      'totalServers': totalServers,
      'activeServers': activeServersCount,
      'connectedServers': connectedServersCount,
      'totalRequestsToday': totalRequestsToday,
      'serversByStatus': {
        'connected': _servers.where((s) => s.status == ServerStatus.connected).length,
        'disconnected': _servers.where((s) => s.status == ServerStatus.disconnected).length,
        'error': _servers.where((s) => s.status == ServerStatus.error).length,
        'pending': _servers.where((s) => s.status == ServerStatus.pending).length,
      },
    };
  }
}
