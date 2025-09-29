import 'package:uuid/uuid.dart';

enum ServerStatus { connected, disconnected, error, pending }

class ServerConfig {
  final String id;
  final String name;
  final String baseUrl;
  final String? apiKey;
  final String webhookUrl;
  final String webhookSecret;
  final bool isActive;
  final ServerStatus status;
  final DateTime createdAt;
  final DateTime? lastSync;
  final Map<String, String> customHeaders;
  final int timeoutSeconds;
  final int retryAttempts;
  final int requestCount;
  final DateTime? lastRequestTime;

  ServerConfig({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.apiKey,
    required this.webhookUrl,
    required this.webhookSecret,
    this.isActive = true,
    this.status = ServerStatus.pending,
    required this.createdAt,
    this.lastSync,
    this.customHeaders = const {},
    this.timeoutSeconds = 30,
    this.retryAttempts = 3,
    this.requestCount = 0,
    this.lastRequestTime,
  });

  ServerConfig copyWith({
    String? id,
    String? name,
    String? baseUrl,
    String? apiKey,
    String? webhookUrl,
    String? webhookSecret,
    bool? isActive,
    ServerStatus? status,
    DateTime? createdAt,
    DateTime? lastSync,
    Map<String, String>? customHeaders,
    int? timeoutSeconds,
    int? retryAttempts,
    int? requestCount,
    DateTime? lastRequestTime,
  }) {
    return ServerConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      webhookUrl: webhookUrl ?? this.webhookUrl,
      webhookSecret: webhookSecret ?? this.webhookSecret,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      lastSync: lastSync ?? this.lastSync,
      customHeaders: customHeaders ?? this.customHeaders,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      retryAttempts: retryAttempts ?? this.retryAttempts,
      requestCount: requestCount ?? this.requestCount,
      lastRequestTime: lastRequestTime ?? this.lastRequestTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'baseUrl': baseUrl,
      'apiKey': apiKey,
      'webhookUrl': webhookUrl,
      'webhookSecret': webhookSecret,
      'isActive': isActive,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'lastSync': lastSync?.toIso8601String(),
      'customHeaders': customHeaders,
      'timeoutSeconds': timeoutSeconds,
      'retryAttempts': retryAttempts,
      'requestCount': requestCount,
      'lastRequestTime': lastRequestTime?.toIso8601String(),
    };
  }

  factory ServerConfig.fromJson(Map<String, dynamic> json) {
    return ServerConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      baseUrl: json['baseUrl'] as String,
      apiKey: json['apiKey'] as String?,
      webhookUrl: json['webhookUrl'] as String,
      webhookSecret: json['webhookSecret'] as String,
      isActive: json['isActive'] as bool? ?? true,
      status: ServerStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ServerStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastSync: json['lastSync'] != null 
          ? DateTime.parse(json['lastSync'] as String) 
          : null,
      customHeaders: Map<String, String>.from(json['customHeaders'] ?? {}),
      timeoutSeconds: json['timeoutSeconds'] as int? ?? 30,
      retryAttempts: json['retryAttempts'] as int? ?? 3,
      requestCount: json['requestCount'] as int? ?? 0,
      lastRequestTime: json['lastRequestTime'] != null 
          ? DateTime.parse(json['lastRequestTime'] as String) 
          : null,
    );
  }

  static ServerConfig createNew({
    required String name,
    required String baseUrl,
    String? apiKey,
  }) {
    final id = const Uuid().v4();
    final webhookSecret = _generateWebhookSecret();
    
    return ServerConfig(
      id: id,
      name: name,
      baseUrl: baseUrl,
      apiKey: apiKey,
      webhookUrl: 'https://your-app.com/webhooks/server/$id',
      webhookSecret: webhookSecret,
      createdAt: DateTime.now(),
    );
  }

  static String _generateWebhookSecret() {
    return const Uuid().v4().replaceAll('-', '');
  }

  String get statusDisplayName {
    switch (status) {
      case ServerStatus.connected:
        return 'Connected';
      case ServerStatus.disconnected:
        return 'Disconnected';
      case ServerStatus.error:
        return 'Error';
      case ServerStatus.pending:
        return 'Pending';
    }
  }

  String get statusColor {
    switch (status) {
      case ServerStatus.connected:
        return 'green';
      case ServerStatus.disconnected:
        return 'gray';
      case ServerStatus.error:
        return 'red';
      case ServerStatus.pending:
        return 'yellow';
    }
  }

  String get lastRequestDisplay {
    if (lastRequestTime == null) return 'Never';
    
    final now = DateTime.now();
    final difference = now.difference(lastRequestTime!);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
