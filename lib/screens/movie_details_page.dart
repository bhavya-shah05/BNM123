
import 'package:material_ui/material_ui.dart';
import '../services/review_service.dart';

class MovieDetailsPage extends StatefulWidget {
  final String movieId;
  final String movieName;
  final String imagePath;
  final String description;

  const MovieDetailsPage({
    super.key,
    required this.movieId,
    required this.movieName,
    required this.imagePath,
    required this.description,
  });

  @override
  State<MovieDetailsPage> createState() =>
      _MovieDetailsPageState();
}

class _MovieDetailsPageState extends State<MovieDetailsPage> {

  int selectedRating = 0;

  final TextEditingController reviewController =
      TextEditingController();

  bool isSubmitting = false;

  bool submitSuccess = false;

  late Future<List<dynamic>> reviewsFuture;

  @override
  void initState() {
    super.initState();

    reviewsFuture =
        ReviewService.getReviews(widget.movieId);
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  Future<void> submitReview() async {

    if (selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
        ),
      );
      return;
    }

    if (reviewController.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a review'),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
      submitSuccess = false;
    });

    try {

      await ReviewService.submitReview(
        movieId: widget.movieId,
        rating: selectedRating,
        review: reviewController.text.trim(),
      );

      reviewController.clear();

      if (!mounted) return;

      setState(() {
        selectedRating = 0;
        submitSuccess = true;
        reviewsFuture =
            ReviewService.getReviews(widget.movieId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          content: Text('Review submitted successfully!'),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      setState(() {
        submitSuccess = false;
      });

      final message = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF242327),

      appBar: AppBar(
        backgroundColor: const Color(0xFF242327),
        foregroundColor: Colors.white,
        title: const Text('Movie Details'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                widget.imagePath,
                width: double.infinity,
                height: 260,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              widget.movieName,
              style: const TextStyle(
                color: Color(0xFFF4D928),
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              widget.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Rate this movie',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: List.generate(5, (index) {

                final starNumber = index + 1;

                return IconButton(
                  onPressed: () {
                    setState(() {
                      selectedRating = starNumber;
                    });
                  },

                  icon: Icon(
                    Icons.star,
                    size: 35,
                    color: starNumber <= selectedRating
                        ? const Color(0xFFF4D928)
                        : Colors.grey,
                  ),
                );
              }),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: reviewController,
              maxLength: 1000,
              maxLines: 4,

              style: const TextStyle(
                color: Colors.white,
              ),

              decoration: InputDecoration(
                hintText: 'Write your movie review...',
                hintStyle: const TextStyle(
                  color: Colors.white54,
                ),

                filled: true,
                fillColor: const Color(0xFF39383E),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : submitReview,

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF4D928),
                  foregroundColor: Colors.black,
                ),

                child: isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.black,
                        ),
                      )
                    : const Text(
                        'Submit Review',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            if (submitSuccess) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green),
                ),
                child: const Text(
                  'Review submitted successfully!',
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),

            const Text(
              'User Reviews',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            FutureBuilder<List<dynamic>>(
              future: reviewsFuture,

              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return const Text(
                    'Unable to load reviews.',
                    style: TextStyle(color: Colors.white70),
                  );
                }

                final reviews = snapshot.data ?? [];

                if (reviews.isEmpty) {
                  return const Text(
                    'No reviews yet. Be the first!',
                    style: TextStyle(color: Colors.white70),
                  );
                }

                return Column(
                  children: reviews.map((item) {

                    final review =
                        item as Map<String, dynamic>;

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: const Color(0xFF39383E),
                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Row(
                            children: List.generate(
                              5,
                              (index) => Icon(
                                Icons.star,
                                size: 18,
                                color: index <
                                        (review['rating'] as int)
                                    ? const Color(0xFFF4D928)
                                    : Colors.grey,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            review['review'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            'Posted: ${review['created_at']}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );

                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
