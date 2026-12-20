import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DestinationListScreen(),
    );
  }
}

class Destination {
  final String name, location, image, tag, price;
  final double rating;
  const Destination(this.name, this.location, this.image, this.tag, this.rating, this.price);
}
const _sub = 'images';
const _host = 'unsplash.com';
const _path = 'photo-';

String _photo(String id) => 'https://$_sub.$_host/$_path$id?w=800';

final destinations = [
  Destination('Taj Mahal', 'Agra, Uttar Pradesh', _photo('1564507592333-c60657eea523'), 'Heritage', 4.9, '₹6,500'),
  Destination('Jaipur', 'Rajasthan', _photo('1477587458883-47145ed94245'), 'Royal', 4.8, '₹4,800'),
  Destination('Kerala Backwaters', 'Alleppey, Kerala', _photo('1602216056096-3b40cc0c9944'), 'Nature', 4.8, '₹5,200'),
  Destination('Goa', 'Goa', _photo('1512343879784-a960bf40e7f2'), 'Beach', 4.7, '₹3,800'),
  Destination('Varanasi', 'Uttar Pradesh', _photo('1561361513-2d000a50f0dc'), 'Spiritual', 4.6, '₹2,800'),
];


class DestinationListScreen extends StatelessWidget {
  const DestinationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1000 ? 3 : (width >= 600 ? 2 : 1);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore India', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: destinations.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
        ),
        itemBuilder: (context, index) => DestinationCard(item: destinations[index]),
      ),
    );
  }
}


class DestinationCard extends StatefulWidget {
  final Destination item;
  const DestinationCard({super.key, required this.item});

  @override
  State<DestinationCard> createState() => _DestinationCardState();
}

class _DestinationCardState extends State<DestinationCard> {
  bool isFav = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.item;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            d.image,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: Colors.teal.shade700,
              child: const Icon(Icons.landscape, size: 50, color: Colors.white54),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
                stops: [0.45, 1.0],
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            right: 56,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  label: Text(d.tag, style: const TextStyle(fontWeight: FontWeight.bold)),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  backgroundColor: Colors.black54,
                  visualDensity: VisualDensity.compact,
                  label: Text('⭐ ${d.rating}', style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: Colors.white),
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.black),
              onPressed: () => setState(() => isFav = !isFav),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  d.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  '📍 ${d.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${d.price} / night',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text('Booking ${d.name}...')));
                      },
                      child: const Text('Book'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
