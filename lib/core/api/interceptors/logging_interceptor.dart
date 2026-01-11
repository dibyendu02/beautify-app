import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import '../../config/app_config.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (AppConfig.isDevelopment) {
      _logRequest(options);
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (AppConfig.isDevelopment) {
      _logResponse(response);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (AppConfig.isDevelopment) {
      _logError(err);
    }
    handler.next(err);
  }

  void _logRequest(RequestOptions options) {
    final message = StringBuffer();
    message.writeln('🚀 REQUEST [${options.method}] ${options.uri}');
    
    if (options.headers.isNotEmpty) {
      message.writeln('📋 Headers:');
      options.headers.forEach((key, value) {
        // Don't log sensitive headers
        if (_isSensitiveHeader(key)) {
          message.writeln('   $key: ***');
        } else {
          message.writeln('   $key: $value');
        }
      });
    }
    
    if (options.queryParameters.isNotEmpty) {
      message.writeln('🔍 Query Parameters:');
      options.queryParameters.forEach((key, value) {
        message.writeln('   $key: $value');
      });
    }
    
    if (options.data != null) {
      message.writeln('📦 Body:');
      message.writeln('   ${_formatData(options.data)}');
    }

    developer.log(message.toString(), name: 'HTTP_REQUEST');
  }

  void _logResponse(Response response) {
    final message = StringBuffer();
    message.writeln('✅ RESPONSE [${response.statusCode}] ${response.requestOptions.uri}');
    message.writeln('⏱️ Duration: ${DateTime.now().difference(response.requestOptions.extra['start_time'] ?? DateTime.now()).inMilliseconds}ms');
    
    if (response.headers.map.isNotEmpty) {
      message.writeln('📋 Headers:');
      response.headers.map.forEach((key, value) {
        message.writeln('   $key: ${value.join(', ')}');
      });
    }
    
    if (response.data != null) {
      message.writeln('📦 Body:');
      message.writeln('   ${_formatData(response.data)}');
    }

    developer.log(message.toString(), name: 'HTTP_RESPONSE');
  }

  void _logError(DioException error) {
    final message = StringBuffer();
    message.writeln('❌ ERROR [${error.response?.statusCode ?? 'N/A'}] ${error.requestOptions.uri}');
    message.writeln('🔥 Type: ${error.type}');
    message.writeln('💬 Message: ${error.message}');
    
    if (error.response != null) {
      message.writeln('📦 Response Data:');
      message.writeln('   ${_formatData(error.response!.data)}');
    }
    
    message.writeln('📚 Stack Trace:');
    message.writeln(error.stackTrace.toString());
  
    developer.log(message.toString(), name: 'HTTP_ERROR');
  }

  String _formatData(dynamic data) {
    if (data == null) return 'null';
    
    try {
      // Limit the size of logged data
      final dataString = data.toString();
      if (dataString.length > 1000) {
        return '${dataString.substring(0, 1000)}... (truncated)';
      }
      return dataString;
    } catch (e) {
      return 'Unable to format data: $e';
    }
  }

  bool _isSensitiveHeader(String headerName) {
    const sensitiveHeaders = [
      'authorization',
      'cookie',
      'x-api-key',
      'x-auth-token',
    ];
    
    return sensitiveHeaders.contains(headerName.toLowerCase());
  }
}