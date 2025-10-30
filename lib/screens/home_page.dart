import 'package:flutter/material.dart';

import '../models/hotel_model.dart';
import '../services/api_service.dart';
import '../widgets/hotel_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  List<Hotel> hotels = [];
  bool isLoading = false;
  int currentPage = 1;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchHotels();
  }

  Future<void> _fetchHotels({bool isSearch = false}) async {
    if (isLoading) return;
    setState(() => isLoading = true);

    try {
      final results = isSearch
          ? await _apiService.searchHotels(_searchController.text.trim())
          : await _apiService.fetchHotels(page: currentPage);

      setState(() => hotels = results);
    } catch (e) {
      print("! Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _onSearch() {
    setState(() => currentPage = 1);
    _fetchHotels(isSearch: true);
  }

  void _onPageSelected(int page) {
    setState(() => currentPage = page);
    _fetchHotels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels List'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by property name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _fetchHotels();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _onSearch(),
            ),
          ),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else
            Expanded(
              child: ListView.builder(
                itemCount: hotels.length,
                itemBuilder: (context, index) =>
                    HotelCard(hotel: hotels[index]),
              ),
            ),
          _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (index) {
          final pageNumber = index + 1;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ElevatedButton(
              onPressed: () => _onPageSelected(pageNumber),
              style: ElevatedButton.styleFrom(
                backgroundColor: currentPage == pageNumber
                    ? Colors.blue
                    : Colors.grey.shade300,
              ),
              child: Text(
                '$pageNumber',
                style: TextStyle(
                  color: currentPage == pageNumber
                      ? Colors.white
                      : Colors.black,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
