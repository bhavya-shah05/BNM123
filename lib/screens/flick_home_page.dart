
import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';
import 'movie_details_page.dart';

class FlickHomePage extends StatefulWidget {
  const FlickHomePage({super.key});

  @override
  State<FlickHomePage> createState() => _FlickHomePageState();
}

class _FlickHomePageState extends State<FlickHomePage> {
  String selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF242327),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                buildHeader(),
                const SizedBox(height: 15),
                buildCategories(),
                const SizedBox(height: 14),
                buildFeaturedMovie(),
                const SizedBox(height: 22),
                buildMovies(),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: buildBottomNavigation(),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'F',
                  style: TextStyle(
                    color: Color(0xFFF4D928),
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: 'LICK',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          Row(
            children: [
              IconButton(
                onPressed: () async {
                  await AuthService.signOut();
                },
                icon: const Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: 22,
                ),
              ),

              const Icon(
                Icons.emoji_events,
                color: Colors.white,
                size: 23,
              ),

              const SizedBox(width: 15),

              const Icon(
                Icons.notification_add,
                color: Colors.white,
                size: 23,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildCategories() {
    final List<String> categories = [
      'All',
      'Genre',
      'Show',
      'Movie',
      'Friends',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          bool isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFDCECCF)
                    : const Color(0xFFE6E6E6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                category,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildFeaturedMovie() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 2.0,
            child: Image.asset(
              'assets/images/avengers_banner.jpg',
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),

        const SizedBox(height: 7),

        const Text(
          'Avengers Infinity War',
          style: TextStyle(
            color: Color(0xFFF4D928),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 3),

        const Text(
          '3hrs 1min',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  
Widget buildMoviePoster({
  required String movieId,
  required String movieName,
  required String imagePath,
  required String description,
}) {
  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MovieDetailsPage(
            movieId: movieId,
            movieName: movieName,
            imagePath: imagePath,
            description: description,
          ),
        ),
      );
    },

    child: ClipRRect(
      borderRadius: BorderRadius.circular(13),

      child: AspectRatio(
        aspectRatio: 0.66,

        child: Image.asset(
          imagePath,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    ),
  );
}


  
Widget buildMovies() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,

    children: [

      const Text(
        'Movies :',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),

      const SizedBox(height: 12),

      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.66,

        children: [

          buildMoviePoster(
            movieId: 'joker',
            movieName: 'Joker',
            imagePath: 'assets/images/joker.jpg',
            description:
                'A psychological thriller following Arthur Fleck.',
          ),

          buildMoviePoster(
            movieId: 'matrix',
            movieName: 'The Matrix',
            imagePath: 'assets/images/matrix.jpg',
            description:
                'A science-fiction story about a simulated reality.',
          ),

        ],
      ),
    ],
  );
}


  Widget buildBottomNavigation() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF35343A),
        border: Border.all(
          color: const Color(0xFF55545A),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(
            Icons.home_filled,
            color: Colors.white,
            size: 23,
          ),
          const Icon(
            Icons.search,
            color: Colors.white,
            size: 24,
          ),
          const Icon(
            Icons.add,
            color: Color(0xFFF4E82C),
            size: 29,
          ),
          const Icon(
            Icons.video_library,
            color: Colors.white,
            size: 23,
          ),
          const Icon(
            Icons.person,
            color: Colors.white,
            size: 24,
          ),
        ],
      ),
    );
  }
}
