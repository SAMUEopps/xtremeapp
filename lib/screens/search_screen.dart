import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _searchResults = [];
  List<String> _recentSearches = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  final List<String> _popularSearches = [
    "X-Treme Pro",
    "Velocity",
    "Limited Edition",
    "Gold Series",
    "Luxury",
    "Basketball",
    "Sneakers",
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
  }

  void _loadRecentSearches() {
    // In a real app, load from SharedPreferences or local storage
    _recentSearches = [
      "X-Treme Pro",
      "Black Edition",
      "Yellow Sneakers",
    ];
  }

  void _saveRecentSearch(String query) {
    if (query.trim().isEmpty) return;
    if (!_recentSearches.contains(query)) {
      setState(() {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 5) {
          _recentSearches.removeLast();
        }
      });
    }
  }

  void _removeRecentSearch(int index) {
    setState(() {
      _recentSearches.removeAt(index);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final results = await ApiService.searchProducts(query);
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
      _saveRecentSearch(query);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error searching: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchResults = [];
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Search",
                    style: TextStyle(
                      color: Color(0xFF15120b),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 50,
                    height: 4,
                    color: const Color(0xFFfcbd04),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFd6d6d6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFd6d6d6).withOpacity(0.3),
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onSubmitted: _performSearch,
                  style: const TextStyle(color: Color(0xFF15120b)),
                  decoration: InputDecoration(
                    hintText: "Search for shoes...",
                    hintStyle: const TextStyle(color: Color(0xFF8b6201)),
                    border: InputBorder.none,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFFfcbd04),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Color(0xFF8b6201),
                            ),
                            onPressed: _clearSearch,
                          )
                        : null,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Search Results or Initial Content
            Expanded(
              child: _hasSearched
                  ? _buildSearchResults()
                  : _buildInitialContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Popular Searches
          const Text(
            "Popular Searches",
            style: TextStyle(
              color: Color(0xFF15120b),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _popularSearches.map((search) {
              return GestureDetector(
                onTap: () {
                  _searchController.text = search;
                  _performSearch(search);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFfcbd04).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFFfcbd04).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    search,
                    style: const TextStyle(
                      color: Color(0xFF15120b),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 32),

          // Recent Searches
          if (_recentSearches.isNotEmpty) ...[
            const Text(
              "Recent Searches",
              style: TextStyle(
                color: Color(0xFF15120b),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ..._recentSearches.asMap().entries.map((entry) {
              final index = entry.key;
              final search = entry.value;
              return _buildRecentSearchItem(search, index);
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentSearchItem(String query, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(
            Icons.access_time,
            color: Color(0xFF8b6201),
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                _searchController.text = query;
                _performSearch(query);
              },
              child: Text(
                query,
                style: const TextStyle(
                  color: Color(0xFF15120b),
                  fontSize: 14,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close,
              color: Color(0xFF8b6201),
              size: 18,
            ),
            onPressed: () => _removeRecentSearch(index),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFfcbd04),
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              "No products found",
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Try searching with different keywords",
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return ProductCard(
          product: _searchResults[index],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailScreen(
                  productId: _searchResults[index].id,
                ),
              ),
            );
          },
        );
      },
    );
  }
}