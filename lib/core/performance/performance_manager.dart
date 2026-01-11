import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PerformanceManager {
  static final PerformanceManager _instance = PerformanceManager._internal();
  factory PerformanceManager() => _instance;
  PerformanceManager._internal();

  final List<PerformanceMetric> _metrics = [];
  Timer? _memoryMonitorTimer;
  bool _isMonitoring = false;

  // Initialize performance monitoring
  void initialize() {
    if (kDebugMode || kProfileMode) {
      _startMemoryMonitoring();
      _setupFrameCallbacks();
      _isMonitoring = true;
      debugPrint('Performance monitoring initialized');
    }
  }

  // Start monitoring memory usage
  void _startMemoryMonitoring() {
    _memoryMonitorTimer = Timer.periodic(
      const Duration(seconds: 30),
      (timer) => _recordMemoryUsage(),
    );
  }

  // Setup frame timing callbacks
  void _setupFrameCallbacks() {
    WidgetsBinding.instance.addTimingsCallback((timings) {
      for (final timing in timings) {
        final metric = PerformanceMetric(
          type: MetricType.frameTime,
          value: timing.totalSpan.inMicroseconds / 1000.0, // Convert to ms
          timestamp: DateTime.now(),
          metadata: {
            'buildDuration': timing.buildDuration.inMicroseconds / 1000.0,
            'rasterDuration': timing.rasterDuration.inMicroseconds / 1000.0,
            'vsyncOverhead': timing.vsyncOverhead.inMicroseconds / 1000.0,
          },
        );
        _recordMetric(metric);
      }
    });
  }

  // Record memory usage
  void _recordMemoryUsage() {
    if (Platform.isAndroid || Platform.isIOS) {
      SystemChannels.platform.invokeMethod('getMemoryUsage').then((value) {
        if (value != null) {
          final metric = PerformanceMetric(
            type: MetricType.memoryUsage,
            value: (value as num).toDouble(),
            timestamp: DateTime.now(),
          );
          _recordMetric(metric);
        }
      }).catchError((error) {
        debugPrint('Failed to get memory usage: $error');
      });
    }
  }

  // Record a performance metric
  void _recordMetric(PerformanceMetric metric) {
    _metrics.add(metric);
    
    // Keep only recent metrics (last 1000)
    if (_metrics.length > 1000) {
      _metrics.removeAt(0);
    }

    // Log slow frames
    if (metric.type == MetricType.frameTime && metric.value > 16.67) {
      debugPrint('Slow frame detected: ${metric.value.toStringAsFixed(2)}ms');
    }

    // Log high memory usage
    if (metric.type == MetricType.memoryUsage && metric.value > 100) {
      debugPrint('High memory usage: ${metric.value.toStringAsFixed(2)}MB');
    }
  }

  // Measure execution time of a function
  Future<T> measureAsync<T>(
    String name,
    Future<T> Function() function,
  ) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      final result = await function();
      stopwatch.stop();
      
      final metric = PerformanceMetric(
        type: MetricType.operationTime,
        value: stopwatch.elapsedMilliseconds.toDouble(),
        timestamp: DateTime.now(),
        metadata: {'operation': name},
      );
      _recordMetric(metric);
      
      if (kDebugMode) {
        debugPrint('$name took ${stopwatch.elapsedMilliseconds}ms');
      }
      
      return result;
    } catch (error) {
      stopwatch.stop();
      
      final metric = PerformanceMetric(
        type: MetricType.operationTime,
        value: stopwatch.elapsedMilliseconds.toDouble(),
        timestamp: DateTime.now(),
        metadata: {
          'operation': name,
          'error': error.toString(),
        },
      );
      _recordMetric(metric);
      
      rethrow;
    }
  }

  // Measure synchronous operations
  T measureSync<T>(String name, T Function() function) {
    final stopwatch = Stopwatch()..start();
    
    try {
      final result = function();
      stopwatch.stop();
      
      final metric = PerformanceMetric(
        type: MetricType.operationTime,
        value: stopwatch.elapsedMilliseconds.toDouble(),
        timestamp: DateTime.now(),
        metadata: {'operation': name},
      );
      _recordMetric(metric);
      
      if (kDebugMode && stopwatch.elapsedMilliseconds > 5) {
        debugPrint('$name took ${stopwatch.elapsedMilliseconds}ms');
      }
      
      return result;
    } catch (error) {
      stopwatch.stop();
      
      final metric = PerformanceMetric(
        type: MetricType.operationTime,
        value: stopwatch.elapsedMilliseconds.toDouble(),
        timestamp: DateTime.now(),
        metadata: {
          'operation': name,
          'error': error.toString(),
        },
      );
      _recordMetric(metric);
      
      rethrow;
    }
  }

  // Get performance statistics
  PerformanceStats getStats() {
    final frameMetrics = _metrics
        .where((m) => m.type == MetricType.frameTime)
        .map((m) => m.value)
        .toList();

    final memoryMetrics = _metrics
        .where((m) => m.type == MetricType.memoryUsage)
        .map((m) => m.value)
        .toList();

    final operationMetrics = _metrics
        .where((m) => m.type == MetricType.operationTime)
        .map((m) => m.value)
        .toList();

    return PerformanceStats(
      averageFrameTime: frameMetrics.isNotEmpty
          ? frameMetrics.reduce((a, b) => a + b) / frameMetrics.length
          : 0,
      slowFrames: frameMetrics.where((f) => f > 16.67).length,
      totalFrames: frameMetrics.length,
      averageMemoryUsage: memoryMetrics.isNotEmpty
          ? memoryMetrics.reduce((a, b) => a + b) / memoryMetrics.length
          : 0,
      peakMemoryUsage: memoryMetrics.isNotEmpty
          ? memoryMetrics.reduce((a, b) => a > b ? a : b)
          : 0,
      averageOperationTime: operationMetrics.isNotEmpty
          ? operationMetrics.reduce((a, b) => a + b) / operationMetrics.length
          : 0,
      totalOperations: operationMetrics.length,
    );
  }

  // Get recent metrics
  List<PerformanceMetric> getRecentMetrics({
    Duration? duration,
    MetricType? type,
  }) {
    final cutoff = duration != null
        ? DateTime.now().subtract(duration)
        : DateTime.now().subtract(const Duration(minutes: 5));

    return _metrics.where((metric) {
      final inTimeRange = metric.timestamp.isAfter(cutoff);
      final matchesType = type == null || metric.type == type;
      return inTimeRange && matchesType;
    }).toList();
  }

  // Log performance report
  void logReport() {
    if (!kDebugMode) return;

    final stats = getStats();
    debugPrint('''
=== Performance Report ===
Average Frame Time: ${stats.averageFrameTime.toStringAsFixed(2)}ms
Slow Frames: ${stats.slowFrames}/${stats.totalFrames} (${(stats.slowFrames / stats.totalFrames * 100).toStringAsFixed(1)}%)
Average Memory Usage: ${stats.averageMemoryUsage.toStringAsFixed(2)}MB
Peak Memory Usage: ${stats.peakMemoryUsage.toStringAsFixed(2)}MB
Average Operation Time: ${stats.averageOperationTime.toStringAsFixed(2)}ms
Total Operations: ${stats.totalOperations}
==========================
''');
  }

  // Clear metrics
  void clearMetrics() {
    _metrics.clear();
  }

  // Dispose resources
  void dispose() {
    _memoryMonitorTimer?.cancel();
    _metrics.clear();
    _isMonitoring = false;
  }

  bool get isMonitoring => _isMonitoring;
}

// Performance metric types
enum MetricType {
  frameTime,
  memoryUsage,
  operationTime,
  networkTime,
  buildTime,
}

// Performance metric data class
class PerformanceMetric {
  final MetricType type;
  final double value;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const PerformanceMetric({
    required this.type,
    required this.value,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'type': type.toString(),
    'value': value,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
  };
}

// Performance statistics
class PerformanceStats {
  final double averageFrameTime;
  final int slowFrames;
  final int totalFrames;
  final double averageMemoryUsage;
  final double peakMemoryUsage;
  final double averageOperationTime;
  final int totalOperations;

  const PerformanceStats({
    required this.averageFrameTime,
    required this.slowFrames,
    required this.totalFrames,
    required this.averageMemoryUsage,
    required this.peakMemoryUsage,
    required this.averageOperationTime,
    required this.totalOperations,
  });

  double get frameDropPercentage => 
      totalFrames > 0 ? (slowFrames / totalFrames) * 100 : 0;

  bool get hasPerformanceIssues => 
      frameDropPercentage > 5 || // >5% slow frames
      peakMemoryUsage > 200 || // >200MB peak memory
      averageOperationTime > 100; // >100ms average operation time

  Map<String, dynamic> toJson() => {
    'averageFrameTime': averageFrameTime,
    'slowFrames': slowFrames,
    'totalFrames': totalFrames,
    'frameDropPercentage': frameDropPercentage,
    'averageMemoryUsage': averageMemoryUsage,
    'peakMemoryUsage': peakMemoryUsage,
    'averageOperationTime': averageOperationTime,
    'totalOperations': totalOperations,
    'hasPerformanceIssues': hasPerformanceIssues,
  };
}

// Performance monitoring widget
class PerformanceMonitor extends StatefulWidget {
  final Widget child;
  final bool showOverlay;

  const PerformanceMonitor({
    Key? key,
    required this.child,
    this.showOverlay = false,
  }) : super(key: key);

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor> {
  Timer? _updateTimer;
  PerformanceStats? _currentStats;

  @override
  void initState() {
    super.initState();
    if (widget.showOverlay && kDebugMode) {
      _updateTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _updateStats(),
      );
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  void _updateStats() {
    if (mounted) {
      setState(() {
        _currentStats = PerformanceManager().getStats();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.showOverlay && kDebugMode && _currentStats != null)
          Positioned(
            top: 100,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'FPS: ${(1000 / _currentStats!.averageFrameTime).toStringAsFixed(1)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    'MEM: ${_currentStats!.averageMemoryUsage.toStringAsFixed(1)}MB',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    'DROPS: ${_currentStats!.frameDropPercentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: _currentStats!.frameDropPercentage > 5 
                          ? Colors.red 
                          : Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// Performance-optimized widget builder
class OptimizedBuilder extends StatelessWidget {
  final Widget Function(BuildContext) builder;
  final String? debugLabel;

  const OptimizedBuilder({
    Key? key,
    required this.builder,
    this.debugLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (kDebugMode && debugLabel != null) {
      return PerformanceManager().measureSync(
        'Build($debugLabel)',
        () => builder(context),
      );
    }
    return builder(context);
  }
}

// Extensions for performance tracking
extension PerformanceExtensions on Future {
  Future<T> trackPerformance<T>(String operationName) {
    return PerformanceManager().measureAsync(operationName, () => this as Future<T>);
  }
}

extension SyncPerformanceExtensions on Function {
  T trackSync<T>(String operationName) {
    return PerformanceManager().measureSync(operationName, () => this() as T);
  }
}