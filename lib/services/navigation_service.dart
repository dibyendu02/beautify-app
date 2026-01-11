import 'package:flutter/material.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Safe navigation methods that handle potential null contexts
  Future<T?> navigateTo<T>(Widget screen) async {
    final context = navigatorKey.currentContext;
    if (context != null) {
      try {
        return await Navigator.of(context).push<T>(
          MaterialPageRoute(builder: (_) => screen),
        );
      } catch (e) {
        debugPrint('Navigation error: $e');
        return null;
      }
    }
    return null;
  }

  Future<T?> navigateAndReplace<T>(Widget screen) async {
    final context = navigatorKey.currentContext;
    if (context != null) {
      try {
        return await Navigator.of(context).pushReplacement<T, dynamic>(
          MaterialPageRoute(builder: (_) => screen),
        );
      } catch (e) {
        debugPrint('Navigation replace error: $e');
        return null;
      }
    }
    return null;
  }

  void goBack<T>([T? result]) {
    final context = navigatorKey.currentContext;
    if (context != null && Navigator.canPop(context)) {
      try {
        Navigator.of(context).pop(result);
      } catch (e) {
        debugPrint('Go back error: $e');
      }
    }
  }

  void showSnackBar(String message, {bool isError = false}) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isError ? Colors.red : Colors.green,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      } catch (e) {
        debugPrint('SnackBar error: $e');
      }
    }
  }

  void showErrorDialog(String title, String message) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      try {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(title),
              content: Text(message),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      } catch (e) {
        debugPrint('Error dialog error: $e');
      }
    }
  }
}