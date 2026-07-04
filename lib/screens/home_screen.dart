import 'package:extreme_app/providers/cart_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _productsFuture;
  late Future<List<Product>> _featuredProductsFuture;
  late Future<List<Category>> _categoriesFuture;
  
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _productsFuture = ApiService.getProducts();
    _featuredProductsFuture = ApiService.getFeaturedProducts();
    _categoriesFuture = ApiService.getCategories();
    
    _productsFuture.then((products) {
      setState(() {
        _allProducts = products;
        _filteredProducts = products;
      });
    });
  }

  /*void _filterByCategory(String categoryName) {
    setState(() {
      _selectedCategory = categoryName;
      if (categoryName == 'All') {
        _filteredProducts = _allProducts;
      } else {
        _filteredProducts = _allProducts
            .where((product) => 
                product.category == categoryName ||
                product.tags.contains(categoryName.toLowerCase()))
            .toList();
      }
    });
  }*/
 /* void _filterByCategory(String categoryName) {
  setState(() {
    _selectedCategory = categoryName;
    if (categoryName == 'All') {
      _filteredProducts = _allProducts;
    } else {
      _filteredProducts = _allProducts
          .where((product) => 
              product.categoryName == categoryName ||
              product.tags.contains(categoryName.toLowerCase()))
          .toList();
    }
  });
}*/

// lib/screens/home_screen.dart - Update the filter method

void _filterByCategory(String categoryName) {
  setState(() {
    _selectedCategory = categoryName;
    if (categoryName == 'All') {
      _filteredProducts = _allProducts;
    } else {
      _filteredProducts = _allProducts
          .where((product) => 
              product.categoryName == categoryName ||
              product.tags.contains(categoryName.toLowerCase()))
          .toList();
    }
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
           /* SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Xtreme Luxury",
                          style: TextStyle(
                            color: Color(0xFFfcbd04),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Collections",
                          style: TextStyle(
                            color: const Color(0xFF15120b),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFfcbd04).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: Color(0xFFfcbd04),
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),*/

            // lib/screens/home_screen.dart (Add provider and cart badge to header)
// Update the header section to include cart icon with badge:

// Replace the header section in home_screen.dart with:

// Header with Cart Badge
SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Xtreme Luxury",
              style: TextStyle(
                color: Color(0xFFfcbd04),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Collections",
              style: TextStyle(
                color: const Color(0xFF15120b),
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        // Cart Icon with Badge
        Consumer<CartProvider>(
          builder: (context, cartProvider, child) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFfcbd04).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/cart'),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: Color(0xFFfcbd04),
                      size: 28,
                    ),
                  ),
                ),
                if (cartProvider.itemCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFfcbd04),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        '${cartProvider.itemCount}',
                        style: const TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  ),
),
            
            // Hero Banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFfcbd04), Color(0xFFd49903)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "NEW ARRIVAL",
                        style: TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "X-Treme \nLuxury",
                        style: TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15120b),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Shop Now",
                              style: TextStyle(
                                color: Color(0xFFfcbd04),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward,
                              color: Color(0xFFfcbd04),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            
            // Featured Products Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Featured",
                      style: TextStyle(
                        color: Color(0xFF15120b),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "See All",
                      style: TextStyle(
                        color: const Color(0xFFfcbd04),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            
            // Featured Products Horizontal List
            FutureBuilder<List<Product>>(
              future: _featuredProductsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          color: Color(0xFFfcbd04),
                        ),
                      ),
                    ),
                  );
                }
                
                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.error_outline, color: Colors.grey[400], size: 48),
                            const SizedBox(height: 8),
                            Text(
                              'Failed to load products',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                
                final featuredProducts = snapshot.data ?? [];
                if (featuredProducts.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No featured products available'),
                      ),
                    ),
                  );
                }
                
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: featuredProducts.length,
                      itemBuilder: (context, index) {
                        return ProductCard(
                          product: featuredProducts[index],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  productId: featuredProducts[index].id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                );
              },
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            
            // Categories Section
            FutureBuilder<List<Category>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SliverToBoxAdapter();
                
                final categories = snapshot.data!;
                
                return SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          "Categories",
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            _buildCategoryChip('All', _selectedCategory == 'All'),
                            ...categories.map((category) => 
                              _buildCategoryChip(category.name, _selectedCategory == category.name)
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            
            // Products Grid
            FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFfcbd04),
                      ),
                    ),
                  );
                }
                
                if (snapshot.hasError) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: Colors.grey[400], size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${snapshot.error}',
                            style: TextStyle(color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _loadData();
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFfcbd04),
                              foregroundColor: const Color(0xFF15120b),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                final products = _selectedCategory == 'All' 
                    ? snapshot.data! 
                    : snapshot.data!.where((p) => 
                        p.category == _selectedCategory ||
                        p.tags.contains(_selectedCategory.toLowerCase())
                      ).toList();
                
                if (products.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Text('No products found in this category'),
                    ),
                  );
                }
                
                return SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return ProductCard(
                          product: products[index],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  productId: products[index].id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount: products.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  /*Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => _filterByCategory(label),
        backgroundColor: const Color(0xFFd6d6d6).withOpacity(0.2),
        selectedColor: const Color(0xFFfcbd04),
        checkmarkColor: const Color(0xFF15120b),
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF15120b) : const Color(0xFF15120b),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? const Color(0xFFfcbd04) : const Color(0xFFd6d6d6).withOpacity(0.3),
          ),
        ),
      ),
    );
  }*/

  Widget _buildCategoryChip(String label, bool isSelected) {
  return Container(
    margin: const EdgeInsets.only(right: 12),
    child: FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _filterByCategory(label),
      backgroundColor: const Color(0xFFd6d6d6).withOpacity(0.2),
      selectedColor: const Color(0xFFfcbd04),
      checkmarkColor: const Color(0xFF15120b),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF15120b) : const Color(0xFF15120b),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected 
              ? const Color(0xFFfcbd04) 
              : const Color(0xFFd6d6d6).withOpacity(0.3),
        ),
      ),
    ),
  );
}
}