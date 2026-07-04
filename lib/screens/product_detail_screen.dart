/*import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _productFuture;
  String _selectedSize = '';
  String _selectedColor = '';
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _productFuture = ApiService.getProductById(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<Product>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFfcbd04),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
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
                        _productFuture = ApiService.getProductById(widget.productId);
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
            );
          }

          final product = snapshot.data!;
          
          return CustomScrollView(
            slivers: [
              // App Bar with Image
              SliverAppBar(
                expandedHeight: 400,
                floating: false,
                pinned: true,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF15120b)),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.favorite_border, color: Color(0xFF15120b)),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Color(0xFF15120b)),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Product Images
                      PageView.builder(
                        itemCount: product.images.length,
                        itemBuilder: (context, index) {
                          return Image.network(
                            product.images[index].url,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded / 
                                        loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.image_not_supported,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      // Discount Badge
                      if (product.hasDiscount)
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFfcbd04),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '-${product.discountPercentage.toInt()}%',
                              style: const TextStyle(
                                color: Color(0xFF15120b),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              
              // Product Details
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Brand and SKU
                      if (product.brand != null)
                        Text(
                          product.brand!.toUpperCase(),
                          style: TextStyle(
                            color: const Color(0xFFfcbd04),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      const SizedBox(height: 8),
                      
                      // Product Name
                      Text(
                        product.name,
                        style: const TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Price
                      Row(
                        children: [
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              color: Color(0xFFfcbd04),
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 12),
                            Text(
                              product.formattedComparePrice,
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 20,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      
                      // Stock Status
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: product.totalStock > 0 ? Colors.green : Colors.red,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            product.totalStock > 0 
                                ? 'In Stock (${product.totalStock} available)' 
                                : 'Out of Stock',
                            style: TextStyle(
                              color: product.totalStock > 0 ? Colors.green : Colors.red,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Short Description
                      if (product.shortDescription != null) ...[
                        Text(
                          product.shortDescription!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Colors
                      if (product.colors.isNotEmpty) ...[
                        const Text(
                          'Color',
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          children: product.colors.map((color) {
                            final isSelected = _selectedColor == color.name;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedColor = color.name;
                                });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Color(int.parse('0xFF${color.hex.substring(1)}')),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected 
                                            ? const Color(0xFFfcbd04) 
                                            : Colors.transparent,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    color.name,
                                    style: TextStyle(
                                      color: isSelected 
                                          ? const Color(0xFFfcbd04) 
                                          : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Sizes
                      if (product.sizes.isNotEmpty) ...[
                        const Text(
                          'Size',
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: product.sizes.map((size) {
                            final isSelected = _selectedSize == size.size;
                            final isOutOfStock = size.stock == 0;
                            return GestureDetector(
                              onTap: isOutOfStock ? null : () {
                                setState(() {
                                  _selectedSize = size.size;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? const Color(0xFFfcbd04) 
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isOutOfStock
                                        ? Colors.grey[300]!
                                        : isSelected
                                            ? const Color(0xFFfcbd04)
                                            : const Color(0xFFd6d6d6),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  size.size,
                                  style: TextStyle(
                                    color: isOutOfStock
                                        ? Colors.grey[400]
                                        : isSelected
                                            ? const Color(0xFF15120b)
                                            : const Color(0xFF15120b),
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Quantity
                      const Text(
                        'Quantity',
                        style: TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFd6d6d6)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 20),
                              onPressed: _quantity > 1 ? () {
                                setState(() => _quantity--);
                              } : null,
                            ),
                            Container(
                              width: 40,
                              child: Text(
                                '$_quantity',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 20),
                              onPressed: () {
                                setState(() => _quantity++);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Full Description
                      if (product.description != null) ...[
                        const Text(
                          'Description',
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          product.description!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Product Details
                      const Text(
                        'Product Details',
                        style: TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow('SKU', product.sku),
                      if (product.material != null) 
                        _buildDetailRow('Material', product.material!),
                      if (product.gender.isNotEmpty) 
                        _buildDetailRow('Gender', product.gender),
                      if (product.condition.isNotEmpty) 
                        _buildDetailRow('Condition', product.condition),
                      if (product.styleCode != null) 
                        _buildDetailRow('Style Code', product.styleCode!),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Add to Cart Button
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Add to cart logic
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Added to cart'),
                        backgroundColor: Color(0xFFfcbd04),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFfcbd04),
                    foregroundColor: const Color(0xFF15120b),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Add to Cart',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Buy Now Button
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Buy now logic
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF15120b),
                    side: const BorderSide(color: Color(0xFFfcbd04)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Buy Now',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF15120b),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}*/


// lib/screens/product_detail_screen.dart (UPDATED)
import 'package:extreme_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _productFuture;
  String _selectedSize = '';
  String _selectedColor = '';
  int _quantity = 1;
  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    _productFuture = ApiService.getProductById(widget.productId);
  }

  /*Future<void> _addToCart(Product product) async {
    if (_selectedSize.isEmpty && product.sizes.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a size'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isAddingToCart = true;
    });

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final success = await cartProvider.addToCart(
      productId: product.id,
      quantity: _quantity,
      size: _selectedSize.isEmpty ? null : _selectedSize,
      color: _selectedColor.isEmpty ? null : _selectedColor,
      price: product.price,
    );

    setState(() {
      _isAddingToCart = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
              ? '${product.name} added to cart'
              : cartProvider.errorMessage ?? 'Failed to add to cart',
          ),
          backgroundColor: success ? const Color(0xFFfcbd04) : Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }*/

  // In product_detail_screen.dart, modify _addToCart to handle unauthenticated users:

Future<void> _addToCart(Product product) async {
  // Check if user is logged in
  if (!authService.isLoggedIn) {
    // Show login dialog
    final shouldLogin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('Please login to add items to your cart'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFfcbd04),
              foregroundColor: const Color(0xFF15120b),
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
    
    if (shouldLogin == true && mounted) {
      Navigator.pushNamed(context, '/login');
    }
    return;
  }
  
  // Rest of the add to cart logic...
  if (_selectedSize.isEmpty && product.sizes.isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select a size'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ),
    );
    return;
  }

  setState(() {
    _isAddingToCart = true;
  });

  final cartProvider = Provider.of<CartProvider>(context, listen: false);
  final success = await cartProvider.addToCart(
    productId: product.id,
    quantity: _quantity,
    size: _selectedSize.isEmpty ? null : _selectedSize,
    color: _selectedColor.isEmpty ? null : _selectedColor,
    price: product.price,
  );

  setState(() {
    _isAddingToCart = false;
  });

  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success 
            ? '${product.name} added to cart'
            : cartProvider.errorMessage ?? 'Failed to add to cart',
        ),
        backgroundColor: success ? const Color(0xFFfcbd04) : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

  Future<void> _buyNow(Product product) async {
    if (_selectedSize.isEmpty && product.sizes.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a size'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isAddingToCart = true;
    });

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final success = await cartProvider.addToCart(
      productId: product.id,
      quantity: _quantity,
      size: _selectedSize.isEmpty ? null : _selectedSize,
      color: _selectedColor.isEmpty ? null : _selectedColor,
      price: product.price,
    );

    setState(() {
      _isAddingToCart = false;
    });

    if (success && mounted) {
      // Navigate to cart/checkout
      Navigator.pushNamed(context, '/cart');
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cartProvider.errorMessage ?? 'Failed to process'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<Product>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFfcbd04)),
            );
          }

          if (snapshot.hasError) {
            return Center(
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
                        _productFuture = ApiService.getProductById(widget.productId);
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
            );
          }

          final product = snapshot.data!;
          
          return CustomScrollView(
            slivers: [
              // App Bar with Image
              SliverAppBar(
                expandedHeight: 400,
                floating: false,
                pinned: true,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF15120b)),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  // Cart Icon with Badge
                  Consumer<CartProvider>(
                    builder: (context, cartProvider, child) {
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF15120b)),
                            onPressed: () => Navigator.pushNamed(context, '/cart'),
                          ),
                          if (cartProvider.itemCount > 0)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFfcbd04),
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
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
                  IconButton(
                    icon: const Icon(Icons.favorite_border, color: Color(0xFF15120b)),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Color(0xFF15120b)),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Product Images
                      PageView.builder(
                        itemCount: product.images.length,
                        itemBuilder: (context, index) {
                          return Image.network(
                            product.images[index].url,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded / 
                                        loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.image_not_supported,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      // Discount Badge
                      if (product.hasDiscount)
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFfcbd04),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '-${product.discountPercentage.toInt()}%',
                              style: const TextStyle(
                                color: Color(0xFF15120b),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              
              // Product Details
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Brand and SKU
                      if (product.brand != null)
                        Text(
                          product.brand!.toUpperCase(),
                          style: TextStyle(
                            color: const Color(0xFFfcbd04),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      const SizedBox(height: 8),
                      
                      // Product Name
                      Text(
                        product.name,
                        style: const TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Price
                      Row(
                        children: [
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              color: Color(0xFFfcbd04),
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 12),
                            Text(
                              product.formattedComparePrice,
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 20,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      
                      // Stock Status
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: product.totalStock > 0 ? Colors.green : Colors.red,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            product.totalStock > 0 
                                ? 'In Stock (${product.totalStock} available)' 
                                : 'Out of Stock',
                            style: TextStyle(
                              color: product.totalStock > 0 ? Colors.green : Colors.red,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Short Description
                      if (product.shortDescription != null) ...[
                        Text(
                          product.shortDescription!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Colors
                      if (product.colors.isNotEmpty) ...[
                        const Text(
                          'Color',
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          children: product.colors.map((color) {
                            final isSelected = _selectedColor == color.name;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedColor = color.name;
                                });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Color(int.parse('0xFF${color.hex.substring(1)}')),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected 
                                            ? const Color(0xFFfcbd04) 
                                            : Colors.transparent,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    color.name,
                                    style: TextStyle(
                                      color: isSelected 
                                          ? const Color(0xFFfcbd04) 
                                          : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Sizes
                      if (product.sizes.isNotEmpty) ...[
                        const Text(
                          'Size',
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: product.sizes.map((size) {
                            final isSelected = _selectedSize == size.size;
                            final isOutOfStock = size.stock == 0;
                            return GestureDetector(
                              onTap: isOutOfStock ? null : () {
                                setState(() {
                                  _selectedSize = size.size;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? const Color(0xFFfcbd04) 
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isOutOfStock
                                        ? Colors.grey[300]!
                                        : isSelected
                                            ? const Color(0xFFfcbd04)
                                            : const Color(0xFFd6d6d6),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  size.size,
                                  style: TextStyle(
                                    color: isOutOfStock
                                        ? Colors.grey[400]
                                        : isSelected
                                            ? const Color(0xFF15120b)
                                            : const Color(0xFF15120b),
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Quantity
                      const Text(
                        'Quantity',
                        style: TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFd6d6d6)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 20),
                              onPressed: _quantity > 1 ? () {
                                setState(() => _quantity--);
                              } : null,
                            ),
                            Container(
                              width: 40,
                              child: Text(
                                '$_quantity',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 20),
                              onPressed: () {
                                setState(() => _quantity++);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Full Description
                      if (product.description != null) ...[
                        const Text(
                          'Description',
                          style: TextStyle(
                            color: Color(0xFF15120b),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          product.description!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Product Details
                      const Text(
                        'Product Details',
                        style: TextStyle(
                          color: Color(0xFF15120b),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow('SKU', product.sku),
                      if (product.material != null) 
                        _buildDetailRow('Material', product.material!),
                      if (product.gender.isNotEmpty) 
                        _buildDetailRow('Gender', product.gender),
                      if (product.condition.isNotEmpty) 
                        _buildDetailRow('Condition', product.condition),
                      if (product.styleCode != null) 
                        _buildDetailRow('Style Code', product.styleCode!),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          final product = _productFuture is Future<Product> ? null : null; // We'll get product from snapshot
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Add to Cart Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isAddingToCart ? null : () async {
                        final productSnapshot = await _productFuture;
                        if (productSnapshot != null) {
                          await _addToCart(productSnapshot);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFfcbd04),
                        foregroundColor: const Color(0xFF15120b),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isAddingToCart
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF15120b)),
                              ),
                            )
                          : const Text(
                              'Add to Cart',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Buy Now Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isAddingToCart ? null : () async {
                        final productSnapshot = await _productFuture;
                        if (productSnapshot != null) {
                          await _buyNow(productSnapshot);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF15120b),
                        side: const BorderSide(color: Color(0xFFfcbd04)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Buy Now',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF15120b),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}