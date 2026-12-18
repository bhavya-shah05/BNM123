
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewService {
  static const Duration _requestTimeout = Duration(seconds: 12);

  // Uses BACKEND_URL from .env when set; otherwise uses emulator/localhost defaults.
  static String get baseUrl {
    final envUrl = dotenv.env['BACKEND_URL']?.trim();
    if (envUrl != null && envUrl.isNotEmpty) {
      return envUrl.endsWith('/')
          ? envUrl.substring(0, envUrl.length - 1)
          : envUrl;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  // Get current Supabase login token
  static String getAccessToken() {
    final session =
        Supabase.instance.client.auth.currentSession;

    if (session == null) {
      throw Exception('Please login first');
    }

    return session.accessToken;
  }

  static String _extractError(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } catch (_) {}
    return '$fallback (${response.statusCode})';
  }

  // Submit or update movie review
  static Future<void> submitReview({
    required String movieId,
    required int rating,
    required String review,
  }) async {
    final token = getAccessToken();

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/reviews'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'movie_id': movieId,
              'rating': rating,
              'review': review,
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw Exception(_extractError(response, 'Failed to submit review'));
      }
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    }
  }

  // Fetch all reviews for a movie
  static Future<List<dynamic>> getReviews(
    String movieId,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/reviews/$movieId'))
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw Exception(_extractError(response, 'Failed to fetch reviews'));
      }

      final data = jsonDecode(response.body);

      return data['reviews'] as List<dynamic>;
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    }
  }
}
