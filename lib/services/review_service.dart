
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewService {

  // Android emulator address.
  // Change this for a physical phone or deployed server.
  static const String baseUrl = 'http://10.0.2.2:8000';

  // Get current Supabase login token
  static String getAccessToken() {
    final session =
        Supabase.instance.client.auth.currentSession;

    if (session == null) {
      throw Exception('Please login first');
    }

    return session.accessToken;
  }

  // Submit or update movie review
  static Future<void> submitReview({
    required String movieId,
    required int rating,
    required String review,
  }) async {

    final token = getAccessToken();

    final response = await http.post(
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
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to submit review: ${response.body}'
      );
    }
  }

  // Fetch all reviews for a movie
  static Future<List<dynamic>> getReviews(
    String movieId,
  ) async {

    final response = await http.get(
      Uri.parse('$baseUrl/reviews/$movieId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch reviews');
    }

    final data = jsonDecode(response.body);

    return data['reviews'];
  }
}
