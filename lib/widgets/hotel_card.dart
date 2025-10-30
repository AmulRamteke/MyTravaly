import 'package:flutter/material.dart';

import '../models/hotel_model.dart';

class HotelCard extends StatelessWidget {
  final Hotel hotel;
  const HotelCard({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: ListTile(
        leading: hotel.imageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  hotel.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported),
                ),
              )
            : const Icon(Icons.hotel, size: 40),
        title: Text(
          hotel.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          hotel.showDetails
              ? '${hotel.city.isNotEmpty ? hotel.city : 'Unknown City'}\n'
                    '⭐ ${hotel.star}  |  ₹${hotel.price}'
              : hotel.city.isNotEmpty
              ? hotel.city
              : 'Unknown City',
          style: const TextStyle(color: Colors.black54),
        ),
        isThreeLine: hotel.showDetails,
      ),
    );
  }
}
