import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:path_provider/path_provider.dart';

class ImageCacheManager {
  static final ImageCacheManager _instance = ImageCacheManager._internal();
  factory ImageCacheManager() => _instance;
  ImageCacheManager._internal();

  late Directory _cacheDirectory;
  final Map<String, Uint8List> _memoryCache = {};
  final Map<String, Future<Uint8List?>> _pendingRequests = {};
  
  // Cache configuration
  static const int maxMemoryCacheSize = 50 * 1024 * 1024; // 50MB
  static const int maxDiskCacheSize = 200 * 1024 * 1024; // 200MB
  static const Duration defaultCacheTimeout = Duration(days: 7);
  
  int _currentMemoryCacheSize = 0;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _cacheDirectory = await _getCacheDirectory();
      await _cleanExpiredCache();
      _isInitialized = true;
      
      // Optimize Flutter's image cache
      PaintingBinding.instance.imageCache.maximumSize = 1000;
      PaintingBinding.instance.imageCache.maximumSizeBytes = 200 << 20; // 200MB
      
      debugPrint('ImageCacheManager initialized');
    } catch (error) {
      debugPrint('Failed to initialize ImageCacheManager: $error');
    }
  }

  Future<Directory> _getCacheDirectory() async {
    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory('${tempDir.path}/beautify_image_cache');
    
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    
    return cacheDir;
  }

  String _getCacheKey(String url) {
    return url.hashCode.toString();
  }

  String _getCacheFilePath(String key) {
    return '${_cacheDirectory.path}/$key.cache';
  }

  // Get image from cache or network
  Future<Uint8List?> getImage(String url) async {
    if (!_isInitialized) await initialize();

    final cacheKey = _getCacheKey(url);

    // Check memory cache first
    if (_memoryCache.containsKey(cacheKey)) {
      debugPrint('Image cache HIT (memory): $url');
      return _memoryCache[cacheKey];
    }

    // Check if request is already pending
    if (_pendingRequests.containsKey(cacheKey)) {
      return await _pendingRequests[cacheKey];
    }

    // Create pending request
    final pendingRequest = _loadImage(url, cacheKey);
    _pendingRequests[cacheKey] = pendingRequest;

    try {
      final result = await pendingRequest;
      return result;
    } finally {
      _pendingRequests.remove(cacheKey);
    }
  }

  Future<Uint8List?> _loadImage(String url, String cacheKey) async {
    try {
      // Check disk cache
      final diskCacheFile = File(_getCacheFilePath(cacheKey));
      
      if (await diskCacheFile.exists()) {
        final fileStats = await diskCacheFile.stat();
        final isExpired = DateTime.now().difference(fileStats.modified) > defaultCacheTimeout;
        
        if (!isExpired) {
          debugPrint('Image cache HIT (disk): $url');
          final bytes = await diskCacheFile.readAsBytes();
          _addToMemoryCache(cacheKey, bytes);
          return bytes;
        } else {
          // Remove expired cache
          await diskCacheFile.delete();
        }
      }

      // Load from network
      debugPrint('Image cache MISS: $url');
      final bytes = await _downloadImage(url);
      
      if (bytes != null) {
        // Cache to disk and memory
        await _cacheToDisk(cacheKey, bytes);
        _addToMemoryCache(cacheKey, bytes);
      }
      
      return bytes;
    } catch (error) {
      debugPrint('Failed to load image $url: $error');
      return null;
    }
  }

  Future<Uint8List?> _downloadImage(String url) async {
    try {
      final httpClient = HttpClient();
      httpClient.connectionTimeout = const Duration(seconds: 10);
      
      final request = await httpClient.getUrl(Uri.parse(url));
      final response = await request.close();
      
      if (response.statusCode == 200) {
        final bytes = await consolidateHttpClientResponseBytes(response);
        return bytes;
      } else {
        debugPrint('Failed to download image: HTTP ${response.statusCode}');
        return null;
      }
    } catch (error) {
      debugPrint('Network error downloading image: $error');
      return null;
    }
  }

  Future<void> _cacheToDisk(String cacheKey, Uint8List bytes) async {
    try {
      final file = File(_getCacheFilePath(cacheKey));
      await file.writeAsBytes(bytes);
      
      // Clean disk cache if it exceeds limit
      await _cleanDiskCacheIfNeeded();
    } catch (error) {
      debugPrint('Failed to cache image to disk: $error');
    }
  }

  void _addToMemoryCache(String cacheKey, Uint8List bytes) {
    // Check memory limit
    while (_currentMemoryCacheSize + bytes.length > maxMemoryCacheSize && _memoryCache.isNotEmpty) {
      _removeLeastRecentlyUsed();
    }

    _memoryCache[cacheKey] = bytes;
    _currentMemoryCacheSize += bytes.length;
  }

  void _removeLeastRecentlyUsed() {
    if (_memoryCache.isEmpty) return;

    final firstKey = _memoryCache.keys.first;
    final bytes = _memoryCache.remove(firstKey);
    if (bytes != null) {
      _currentMemoryCacheSize -= bytes.length;
    }
  }

  Future<void> _cleanDiskCacheIfNeeded() async {
    try {
      final cacheFiles = await _cacheDirectory.list().toList();
      
      // Calculate total cache size
      int totalSize = 0;
      final fileSizes = <FileSystemEntity, int>{};
      
      for (final file in cacheFiles) {
        if (file is File) {
          final stat = await file.stat();
          final size = stat.size;
          totalSize += size;
          fileSizes[file] = size;
        }
      }

      // If cache exceeds limit, remove oldest files
      if (totalSize > maxDiskCacheSize) {
        final sortedFiles = fileSizes.entries.toList()
          ..sort((a, b) => a.key.statSync().modified.compareTo(b.key.statSync().modified));

        int removedSize = 0;
        for (final entry in sortedFiles) {
          if (totalSize - removedSize <= maxDiskCacheSize * 0.8) break; // Keep 80% of limit
          
          await entry.key.delete();
          removedSize += entry.value;
        }
        
        debugPrint('Cleaned disk cache: removed ${removedSize ~/ 1024}KB');
      }
    } catch (error) {
      debugPrint('Failed to clean disk cache: $error');
    }
  }

  Future<void> _cleanExpiredCache() async {
    try {
      final cacheFiles = await _cacheDirectory.list().toList();
      int removedCount = 0;

      for (final file in cacheFiles) {
        if (file is File) {
          final stat = await file.stat();
          final isExpired = DateTime.now().difference(stat.modified) > defaultCacheTimeout;
          
          if (isExpired) {
            await file.delete();
            removedCount++;
          }
        }
      }

      if (removedCount > 0) {
        debugPrint('Cleaned expired cache: removed $removedCount files');
      }
    } catch (error) {
      debugPrint('Failed to clean expired cache: $error');
    }
  }

  // Preload images for better performance
  Future<void> preloadImages(List<String> urls) async {
    final futures = urls.map((url) => getImage(url));
    await Future.wait(futures);
    debugPrint('Preloaded ${urls.length} images');
  }

  // Clear all cache
  Future<void> clearCache() async {
    try {
      // Clear memory cache
      _memoryCache.clear();
      _currentMemoryCacheSize = 0;

      // Clear disk cache
      if (await _cacheDirectory.exists()) {
        await _cacheDirectory.delete(recursive: true);
        await _cacheDirectory.create();
      }

      // Clear Flutter's image cache
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();

      debugPrint('All image cache cleared');
    } catch (error) {
      debugPrint('Failed to clear cache: $error');
    }
  }

  // Get cache statistics
  Future<CacheStats> getCacheStats() async {
    try {
      final cacheFiles = await _cacheDirectory.list().toList();
      int diskCacheSize = 0;
      int fileCount = 0;

      for (final file in cacheFiles) {
        if (file is File) {
          final stat = await file.stat();
          diskCacheSize += stat.size;
          fileCount++;
        }
      }

      return CacheStats(
        memoryCacheSize: _currentMemoryCacheSize,
        memoryCacheCount: _memoryCache.length,
        diskCacheSize: diskCacheSize,
        diskCacheCount: fileCount,
        flutterCacheSize: PaintingBinding.instance.imageCache.currentSizeBytes,
        flutterCacheCount: PaintingBinding.instance.imageCache.currentSize,
      );
    } catch (error) {
      debugPrint('Failed to get cache stats: $error');
      return CacheStats(
        memoryCacheSize: _currentMemoryCacheSize,
        memoryCacheCount: _memoryCache.length,
        diskCacheSize: 0,
        diskCacheCount: 0,
        flutterCacheSize: PaintingBinding.instance.imageCache.currentSizeBytes,
        flutterCacheCount: PaintingBinding.instance.imageCache.currentSize,
      );
    }
  }

  void dispose() {
    _memoryCache.clear();
    _pendingRequests.clear();
    _currentMemoryCacheSize = 0;
  }
}

class CacheStats {
  final int memoryCacheSize;
  final int memoryCacheCount;
  final int diskCacheSize;
  final int diskCacheCount;
  final int flutterCacheSize;
  final int flutterCacheCount;

  const CacheStats({
    required this.memoryCacheSize,
    required this.memoryCacheCount,
    required this.diskCacheSize,
    required this.diskCacheCount,
    required this.flutterCacheSize,
    required this.flutterCacheCount,
  });

  double get memoryCacheSizeMB => memoryCacheSize / (1024 * 1024);
  double get diskCacheSizeMB => diskCacheSize / (1024 * 1024);
  double get flutterCacheSizeMB => flutterCacheSize / (1024 * 1024);
  double get totalCacheSizeMB => memoryCacheSizeMB + diskCacheSizeMB + flutterCacheSizeMB;

  Map<String, dynamic> toJson() => {
    'memoryCacheSize': memoryCacheSize,
    'memoryCacheCount': memoryCacheCount,
    'diskCacheSize': diskCacheSize,
    'diskCacheCount': diskCacheCount,
    'flutterCacheSize': flutterCacheSize,
    'flutterCacheCount': flutterCacheCount,
    'memoryCacheSizeMB': memoryCacheSizeMB,
    'diskCacheSizeMB': diskCacheSizeMB,
    'flutterCacheSizeMB': flutterCacheSizeMB,
    'totalCacheSizeMB': totalCacheSizeMB,
  };
}

// Optimized image widget
class OptimizedCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool fadeIn;
  final Duration fadeInDuration;

  const OptimizedCachedImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.fadeIn = true,
    this.fadeInDuration = const Duration(milliseconds: 300),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: fadeIn ? fadeInDuration : Duration.zero,
      placeholder: (context, url) => placeholder ?? _defaultPlaceholder(),
      errorWidget: (context, url, error) => errorWidget ?? _defaultErrorWidget(),
      cacheManager: _createCacheManager(),
      memCacheWidth: width?.toInt(),
      memCacheHeight: height?.toInt(),
      maxWidthDiskCache: width?.toInt(),
      maxHeightDiskCache: height?.toInt(),
    );
  }

  Widget _defaultPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _defaultErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: const Icon(
        Icons.error_outline,
        color: Colors.grey,
      ),
    );
  }

  dynamic _createCacheManager() {
    // Return null to use default cache manager
    // You can implement a custom cache manager here if needed
    return null;
  }
}

// Progressive image loader for large images
class ProgressiveImageLoader extends StatefulWidget {
  final String imageUrl;
  final String? thumbnailUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;

  const ProgressiveImageLoader({
    Key? key,
    required this.imageUrl,
    this.thumbnailUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
  }) : super(key: key);

  @override
  State<ProgressiveImageLoader> createState() => _ProgressiveImageLoaderState();
}

class _ProgressiveImageLoaderState extends State<ProgressiveImageLoader> {
  bool _isHighResLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Thumbnail or placeholder
        if (widget.thumbnailUrl != null)
          OptimizedCachedImage(
            imageUrl: widget.thumbnailUrl!,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
            placeholder: widget.placeholder,
            fadeIn: false,
          )
        else if (widget.placeholder != null)
          widget.placeholder!,

        // High resolution image
        OptimizedCachedImage(
          imageUrl: widget.imageUrl,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          placeholder: const SizedBox(),
          fadeIn: true,
          fadeInDuration: const Duration(milliseconds: 500),
        ),
      ],
    );
  }
}

// Image preloader utility
class ImagePreloader {
  static final Set<String> _preloadedImages = {};

  static Future<void> preloadImage(String imageUrl) async {
    if (_preloadedImages.contains(imageUrl)) return;

    try {
      final bytes = await ImageCacheManager().getImage(imageUrl);
      if (bytes != null) {
        _preloadedImages.add(imageUrl);
      }
    } catch (error) {
      debugPrint('Failed to preload image $imageUrl: $error');
    }
  }

  static Future<void> preloadImages(List<String> imageUrls) async {
    final futures = imageUrls
        .where((url) => !_preloadedImages.contains(url))
        .map((url) => preloadImage(url));
    
    await Future.wait(futures);
  }

  static void clear() {
    _preloadedImages.clear();
  }

  static bool isPreloaded(String imageUrl) {
    return _preloadedImages.contains(imageUrl);
  }
}