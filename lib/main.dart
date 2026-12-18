import 'package:flutter/material.dart';

void main() => runApp(const TravelApp());

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Incredible India',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      home: const DestinationListScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------
class Destination {
  final String name;
  final String country;
  final String imageUrl;
  final double rating;
  final int pricePerNight;
  final String tag;
  final List<Color> fallbackColors;

  const Destination({
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.rating,
    required this.pricePerNight,
    required this.tag,
    required this.fallbackColors,
  });
}

const destinations = <Destination>[
  Destination(
    name: 'Taj Mahal, Agra',
    country: 'Uttar Pradesh',
    imageUrl:
        'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=800',
    rating: 4.9,
    pricePerNight: 6500,
    tag: 'Heritage',
    fallbackColors: [Color(0xFFEE9CA7), Color(0xFFFFDDE1)],
  ),
  Destination(
    name: 'Jaipur',
    country: 'Rajasthan',
    imageUrl:
        'https://images.unsplash.com/photo-1477587458883-47145ed94245?w=800',
    rating: 4.8,
    pricePerNight: 4800,
    tag: 'Royal',
    fallbackColors: [Color(0xFFFF9966), Color(0xFFFF5E62)],
  ),
  Destination(
    name: 'Kerala Backwaters',
    country: 'Alleppey, Kerala',
    imageUrl:
        'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=800',
    rating: 4.8,
    pricePerNight: 5200,
    tag: 'Nature',
    fallbackColors: [Color(0xFF11998E), Color(0xFF38EF7D)],
  ),
  Destination(
    name: 'Goa',
    country: 'Goa',
    imageUrl:
        'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=800',
    rating: 4.7,
    pricePerNight: 3800,
    tag: 'Beach',
    fallbackColors: [Color(0xFF2193B0), Color(0xFF6DD5ED)],
  ),
  Destination(
    name: 'Varanasi',
    country: 'Uttar Pradesh',
    imageUrl:
        'https://images.unsplash.com/photo-1561361513-2d000a50f0dc?w=800',
    rating: 4.6,
    pricePerNight: 2800,
    tag: 'Spiritual',
    fallbackColors: [Color(0xFFF7971E), Color(0xFFFFD200)],
  ),
];

/// Formats a number with Indian digit grouping, e.g. 125000 -> ₹1,25,000
String formatRupees(int amount) {
  final digits = amount.toString();
  if (digits.length <= 3) return '\u20B9$digits';
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '\u20B9${parts.join(',')},$last3';
}

// ---------------------------------------------------------------------------
// List screen
// ---------------------------------------------------------------------------
class DestinationListScreen extends StatelessWidget {
  const DestinationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore India',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: destinations.length,
        separatorBuilder: (_, __) => const SizedBox(height: 20),
        itemBuilder: (context, index) =>
            DestinationCard(destination: destinations[index]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The Stack-based card
// ---------------------------------------------------------------------------
class DestinationCard extends StatefulWidget {
  final Destination destination;
  const DestinationCard({super.key, required this.destination});

  @override
  State<DestinationCard> createState() => _DestinationCardState();
}

class _DestinationCardState extends State<DestinationCard> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 300,
        // Stack layers its children from bottom (first) to top (last).
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Background image (with gradient fallback)
            Image.network(
              d.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: Colors.grey.shade300,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (_, __, ___) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: d.fallbackColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.landscape,
                    size: 64, color: Colors.white54),
              ),
            ),

            // Layer 2: Dark gradient so text stays readable
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xCC000000),
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),

            // Layer 3: Tag badge (top-left)
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  d.tag,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            // Layer 4: Favorite button (top-right)
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.9),
                ),
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : Colors.black87,
                ),
                onPressed: () => setState(() => _isFavorite = !_isFavorite),
              ),
            ),

            // Layer 5: Rating chip (right side, mid-height)
            Positioned(
              right: 16,
              bottom: 90,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      d.rating.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Layer 6: Title, location and price (bottom-left)
            Positioned(
              left: 20,
              bottom: 20,
              right: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    d.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          d.country,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${formatRupees(d.pricePerNight)} / night',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Layer 7: Book button (bottom-right)
            Positioned(
              right: 16,
              bottom: 20,
              child: FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Booking ${d.name}...')),
                  );
                },
                child: const Text('Book'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}