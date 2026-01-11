import 'package:dio/dio.dart';
import 'package:share_plus/share_plus.dart';
import '../models/referral.dart';

class ReferralService {
  final Dio _dio;

  ReferralService(this._dio);

  // Get user's referral code
  Future<ReferralCode> getReferralCode() async {
    try {
      final response = await _dio.get('/referrals/code');
      return ReferralCode.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Generate a new referral code
  Future<ReferralCode> generateReferralCode() async {
    try {
      final response = await _dio.post('/referrals/code/generate');
      return ReferralCode.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get referral stats
  Future<ReferralStats> getReferralStats() async {
    try {
      final response = await _dio.get('/referrals/stats');
      return ReferralStats.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get user's referrals
  Future<List<Referral>> getReferrals({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      final response = await _dio.get('/referrals', queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
      });
      return (response.data['referrals'] as List)
          .map((json) => Referral.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Apply referral code during signup
  Future<Map<String, dynamic>> applyReferralCode(String code) async {
    try {
      final response = await _dio.post('/referrals/apply', data: {
        'referral_code': code,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Validate referral code
  Future<bool> validateReferralCode(String code) async {
    try {
      final response = await _dio.get('/referrals/validate', queryParameters: {
        'code': code,
      });
      return response.data['valid'] as bool;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get referral leaderboard
  Future<List<ReferralLeaderboard>> getLeaderboard({
    String period = 'month',
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get('/referrals/leaderboard', queryParameters: {
        'period': period,
        'limit': limit,
      });
      return (response.data['leaderboard'] as List)
          .map((json) => ReferralLeaderboard.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Share referral code via native sharing
  Future<void> shareReferralCode(ReferralCode referralCode) async {
    final shareText = '''
🎉 Join Beautify and get ${referralCode.refereeRewardPoints} loyalty points!

Use my referral code: ${referralCode.code}

Discover amazing beauty services near you and earn rewards for every booking!

Download the app: [App Store/Play Store Link]
''';

    await Share.share(
      shareText,
      subject: 'Join me on Beautify!',
    );
  }

  // Share referral via specific platform
  Future<void> shareReferralCodeTo({
    required ReferralCode referralCode,
    required String platform,
  }) async {
    final message = _getReferralMessage(referralCode, platform);
    
    switch (platform.toLowerCase()) {
      case 'whatsapp':
        await _shareToWhatsApp(message);
        break;
      case 'sms':
        await _shareToSMS(message);
        break;
      case 'email':
        await _shareToEmail(referralCode, message);
        break;
      default:
        await Share.share(message);
    }
  }

  String _getReferralMessage(ReferralCode referralCode, String platform) {
    switch (platform.toLowerCase()) {
      case 'whatsapp':
        return '''
🌟 Hey! I found this amazing beauty app called Beautify!

✨ Use my code *${referralCode.code}* and get ${referralCode.refereeRewardPoints} loyalty points
💄 Book beauty services easily
🎁 Earn rewards with every booking

Download: [App Link]
''';
      case 'sms':
        return 'Join Beautify with my code ${referralCode.code} and get ${referralCode.refereeRewardPoints} points! [App Link]';
      case 'email':
        return '''
Hi there!

I've been using Beautify to book beauty services and thought you'd love it too!

Use my referral code ${referralCode.code} when you sign up and you'll get ${referralCode.refereeRewardPoints} loyalty points to start with.

Download the app here: [App Link]

Happy beautifying!
''';
      default:
        return 'Join Beautify with code ${referralCode.code} and get ${referralCode.refereeRewardPoints} points!';
    }
  }

  Future<void> _shareToWhatsApp(String message) async {
    final encodedMessage = Uri.encodeComponent(message);
    await Share.share(message);
  }

  Future<void> _shareToSMS(String message) async {
    await Share.share(message);
  }

  Future<void> _shareToEmail(ReferralCode referralCode, String message) async {
    await Share.share(
      message,
      subject: 'Join me on Beautify - Get ${referralCode.refereeRewardPoints} points!',
    );
  }

  // Track referral link click
  Future<void> trackReferralClick(String referralCode) async {
    try {
      await _dio.post('/referrals/track-click', data: {
        'referral_code': referralCode,
      });
    } catch (e) {
      // Non-critical, log but don't throw
      print('Failed to track referral click: $e');
    }
  }

  Exception _handleError(DioException e) {
    switch (e.response?.statusCode) {
      case 400:
        return ReferralException(e.response?.data['message'] ?? 'Invalid request');
      case 401:
        return UnauthorizedException();
      case 403:
        return ReferralException('Referral code cannot be used');
      case 404:
        return ReferralException('Referral code not found');
      case 409:
        return ReferralException('Referral code already used');
      default:
        return ReferralException(e.message ?? 'An error occurred');
    }
  }
}

class ReferralException implements Exception {
  final String message;
  ReferralException(this.message);

  @override
  String toString() => 'ReferralException: $message';
}

class UnauthorizedException implements Exception {
  @override
  String toString() => 'UnauthorizedException: Please log in again';
}