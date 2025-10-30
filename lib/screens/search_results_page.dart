import 'package:flutter/material.dart';

import '../models/hotel_model.dart';
import '../services/api_service.dart';
import '../widgets/hotel_card.dart';

class SearchResultsPage extends StatefulWidget {
  const SearchResultsPage({super.key});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();
  List<Hotel> _results = [];
  bool _isLoading = false;

  ///

  void _searchHotels() async {
    setState(() => _isLoading = true);
    _results = await _apiService.fetchHotels(page: 1);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Hotels')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search by name, city, state, or country',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchHotels,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) =>
                          HotelCard(hotel: _results[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
