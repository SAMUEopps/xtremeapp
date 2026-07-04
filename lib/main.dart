/*import 'package:flutter/material.dart';

void main() {
  runApp(const XtremeLuxuryApp());
}

class XtremeLuxuryApp extends StatelessWidget {
  const XtremeLuxuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xtreme Luxury Collections',
      theme: ThemeData(
        primaryColor: const Color(0xFFfcbd04),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Poppins',
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFfcbd04),
          secondary: Color(0xFFfcbd04),
          surface: Colors.white,
          onPrimary: Color(0xFF15120b),
          onSurface: Color(0xFF15120b),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    HomePage(),
    CartPage(),
    SearchPage(),
    WishlistPage(),
    ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF15120b),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(Icons.home_outlined, Icons.home, "Home", 0),
                _buildNavItem(Icons.shopping_bag_outlined, Icons.shopping_bag, "Cart", 1),
                _buildNavItem(Icons.search_outlined, Icons.search, "Search", 2),
                _buildNavItem(Icons.favorite_border, Icons.favorite, "Wishlist", 3),
                _buildNavItem(Icons.person_outline, Icons.person, "Profile", 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData outlinedIcon, IconData filledIcon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFfcbd04) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? filledIcon : outlinedIcon,
              color: isSelected ? const Color(0xFF15120b) : Colors.white,
              size: 22,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF15120b),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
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
              const SizedBox(height: 32),
              // Hero Banner
              Container(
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
                      "X-Treme \nVelocity",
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
              const SizedBox(height: 32),
              // Category Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Premium Collection",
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
              const SizedBox(height: 20),
              SizedBox(
                height: 220,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildShoeCard("X-Treme Pro", "\$299", "Black/Yellow"),
                    _buildShoeCard("Velocity X", "\$249", "Black/Gold"),
                    _buildShoeCard("Luxury Ace", "\$359", "White/Yellow"),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Featured
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF15120b),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "LIMITED EDITION",
                            style: TextStyle(
                              color: Color(0xFFfcbd04),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "X-Treme Gold\nSeries",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFfcbd04),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              "Pre-order Now",
                              style: TextStyle(
                                color: Color(0xFF15120b),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFfcbd04).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.star,
                        color: Color(0xFFfcbd04),
                        size: 50,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShoeCard(String title, String price, String subtitle) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFd6d6d6).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFfcbd04).withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Icon(
                Icons.sports_basketball,
                color: const Color(0xFFfcbd04),
                size: 50,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF15120b),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF8b6201),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            price,
            style: const TextStyle(
              color: Color(0xFFfcbd04),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Your Cart",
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
              const SizedBox(height: 32),
              Expanded(
                child: ListView(
                  children: [
                    _buildCartItem("X-Treme Pro", "\$299", "Size: 9"),
                    _buildCartItem("Velocity X", "\$249", "Size: 10"),
                    _buildCartItem("Luxury Ace", "\$359", "Size: 8"),
                  ],
                ),
              ),
              const Divider(color: Color(0xFFd6d6d6), thickness: 1),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total",
                    style: TextStyle(
                      color: Color(0xFF15120b),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    "\$907",
                    style: TextStyle(
                      color: Color(0xFFfcbd04),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFfcbd04),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    "Checkout",
                    style: TextStyle(
                      color: Color(0xFF15120b),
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

  Widget _buildCartItem(String name, String price, String size) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFd6d6d6).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFfcbd04).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.sports_basketball,
              color: Color(0xFFfcbd04),
              size: 35,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF15120b),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  size,
                  style: const TextStyle(
                    color: Color(0xFF8b6201),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              color: Color(0xFFfcbd04),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.close,
            color: Color(0xFF15120b),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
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
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFd6d6d6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFd6d6d6).withOpacity(0.3)),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: "Search for shoes...",
                    hintStyle: TextStyle(color: Color(0xFF8b6201)),
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: Color(0xFFfcbd04)),
                  ),
                  style: TextStyle(color: Color(0xFF15120b)),
                ),
              ),
              const SizedBox(height: 32),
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
                children: [
                  _buildSearchChip("X-Treme Pro"),
                  _buildSearchChip("Velocity"),
                  _buildSearchChip("Limited Edition"),
                  _buildSearchChip("Gold Series"),
                  _buildSearchChip("Luxury"),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                "Recent Searches",
                style: TextStyle(
                  color: Color(0xFF15120b),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _buildRecentSearch("X-Treme Pro"),
              _buildRecentSearch("Black Edition"),
              _buildRecentSearch("Yellow Sneakers"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchChip(String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFfcbd04).withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFfcbd04).withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFF15120b), fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildRecentSearch(String query) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.access_time, color: Color(0xFF8b6201), size: 18),
          const SizedBox(width: 12),
          Text(
            query,
            style: const TextStyle(color: Color(0xFF15120b), fontSize: 14),
          ),
          const Spacer(),
          const Icon(Icons.close, color: Color(0xFF8b6201), size: 18),
        ],
      ),
    );
  }
}

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Wishlist",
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
              const SizedBox(height: 32),
              Expanded(
                child: ListView(
                  children: [
                    _buildWishlistItem("X-Treme Pro", "\$299", "In Stock"),
                    _buildWishlistItem("Velocity X", "\$249", "Low Stock"),
                    _buildWishlistItem("Luxury Ace", "\$359", "In Stock"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWishlistItem(String name, String price, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFd6d6d6).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFfcbd04).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.sports_basketball,
              color: Color(0xFFfcbd04),
              size: 35,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF15120b),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  status,
                  style: TextStyle(
                    color: status == "In Stock" ? const Color(0xFFfcbd04) : const Color(0xFF8b6201),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              color: Color(0xFFfcbd04),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.favorite,
            color: Color(0xFFfcbd04),
            size: 22,
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Profile",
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
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFfcbd04).withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 50,
                        color: Color(0xFFfcbd04),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Alex Morgan",
                      style: TextStyle(
                        color: Color(0xFF15120b),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "alex@xtremeluxury.com",
                      style: TextStyle(
                        color: Color(0xFF8b6201),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _buildProfileMenuItem(Icons.person_outline, "Account Information"),
              _buildProfileMenuItem(Icons.history_outlined, "Order History"),
              _buildProfileMenuItem(Icons.location_on_outlined, "Shipping Addresses"),
              _buildProfileMenuItem(Icons.payment_outlined, "Payment Methods"),
              _buildProfileMenuItem(Icons.logout_outlined, "Log Out"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileMenuItem(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFd6d6d6).withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFd6d6d6).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFfcbd04), size: 22),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF15120b),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Color(0xFF8b6201), size: 20),
          ],
        ),
      ),
    );
  }
}*/

/*import 'package:extreme_app/screens/main_navigation_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const XtremeLuxuryApp());
}

class XtremeLuxuryApp extends StatelessWidget {
  const XtremeLuxuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xtreme Luxury Collections',
      theme: ThemeData(
        primaryColor: const Color(0xFFfcbd04),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Poppins',
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFfcbd04),
          secondary: Color(0xFFfcbd04),
          surface: Colors.white,
          onPrimary: Color(0xFF15120b),
          onSurface: Color(0xFF15120b),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const MainNavigationScreen(),
    );
  }
}*/

/*import 'package:extreme_app/screens/main_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await authService.init();
  runApp(const XtremeLuxuryApp());
}

class XtremeLuxuryApp extends StatelessWidget {
  const XtremeLuxuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xtreme Luxury Collections',
      theme: ThemeData(
        primaryColor: const Color(0xFFfcbd04),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Poppins',
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFfcbd04),
          secondary: Color(0xFFfcbd04),
          surface: Colors.white,
          onPrimary: Color(0xFF15120b),
          onSurface: Color(0xFF15120b),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const MainNavigationScreen(),
    );
  }
}*/


// lib/main.dart (UPDATED)
/*import 'package:extreme_app/screens/login_screen.dart';
import 'package:extreme_app/screens/main_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/cart_provider.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await authService.init();
  runApp(const XtremeLuxuryApp());
}

class XtremeLuxuryApp extends StatelessWidget {
  const XtremeLuxuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()..loadCart()),
      ],
      child: MaterialApp(
        title: 'Xtreme Luxury Collections',
        theme: ThemeData(
          primaryColor: const Color(0xFFfcbd04),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Poppins',
          useMaterial3: true,
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFfcbd04),
            secondary: Color(0xFFfcbd04),
            surface: Colors.white,
            onPrimary: Color(0xFF15120b),
            onSurface: Color(0xFF15120b),
          ),
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const MainNavigationScreen(),
          '/cart': (context) => const CartScreen(),
          '/checkout': (context) => CheckoutScreen(cart: ModalRoute.of(context)!.settings.arguments as dynamic),
          '/orders': (context) => const OrdersScreen(),
          '/order-success': (context) => OrderSuccessScreen(order: ModalRoute.of(context)!.settings.arguments as dynamic),
          '/admin': (context) => const AdminDashboardScreen(),
          '/login': (context) => const LoginScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/order-detail') {
            final order = settings.arguments;
            return MaterialPageRoute(
              builder: (context) => OrderDetailScreen(order: order as dynamic),
            );
          }
          return null;
        },
      ),
    );
  }
}*/

/*import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'services/auth_service.dart';
import 'services/notification_service.dart';

import 'providers/cart_provider.dart';

import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';

import 'widgets/in_app_notification_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Firebase MUST be first
  //await Firebase.initializeApp();
  await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

  // 2. Auth init
  await authService.init();

  // 3. IMPORTANT: Do NOT initialize FCM here (prevents AUTHENTICATION_FAILED)
  runApp(const XtremeLuxuryApp());
}

class XtremeLuxuryApp extends StatelessWidget {
  const XtremeLuxuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CartProvider()..loadCart(),
        ),
      ],
      child: MaterialApp(
        title: 'Xtreme Luxury Collections',

        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          primaryColor: const Color(0xFFfcbd04),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Poppins',
          useMaterial3: true,
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFfcbd04),
            secondary: Color(0xFFfcbd04),
            surface: Colors.white,
            onPrimary: Color(0xFF15120b),
            onSurface: Color(0xFF15120b),
          ),
        ),

        initialRoute: '/',

        routes: {
          '/': (context) => const MainNavigationScreen(),
          '/cart': (context) => const CartScreen(),

          '/checkout': (context) => CheckoutScreen(
                cart: ModalRoute.of(context)!.settings.arguments as dynamic,
              ),

          '/orders': (context) => const OrdersScreen(),

          '/order-success': (context) => OrderSuccessScreen(
                order: ModalRoute.of(context)!.settings.arguments as dynamic,
              ),

          '/admin': (context) => const AdminDashboardScreen(),

          '/login': (context) => const LoginScreen(),
        },

        onGenerateRoute: (settings) {
          if (settings.name == '/order-detail') {
            final order = settings.arguments;
            return MaterialPageRoute(
              builder: (context) => OrderDetailScreen(order: order as dynamic),
            );
          }
          return null;
        },

        // 4. SAFE place to initialize notifications AFTER app is ready
        builder: (context, child) {
          return InAppNotificationWidget(
            child: _AppBootstrap(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}

/// 🚀 SAFE BOOTSTRAP (this fixes your FCM crash)
class _AppBootstrap extends StatefulWidget {
  final Widget child;

  const _AppBootstrap({required this.child});

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    // Delay ensures Android + Firebase + Activity are fully ready
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_initialized) return;
      _initialized = true;

      try {
        await NotificationService().initialize();
      } catch (e) {
        debugPrint("❌ Notification init failed: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}*/


import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'services/auth_service.dart';
import 'services/notification_service.dart';

import 'providers/cart_provider.dart';

import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';

import 'widgets/in_app_notification_widget.dart';

/*Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ 1. Firebase must be FIRST
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ 2. Auth initialization
  await authService.init();

  // ❗ IMPORTANT:
  // DO NOT initialize FCM here (prevents AUTHENTICATION_FAILED)

  runApp(const XtremeLuxuryApp());
}*/

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await authService.init();
  
  // Initialize notifications AFTER auth is ready
  //await NotificationService().initialize();

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  runApp(const XtremeLuxuryApp());
}

class XtremeLuxuryApp extends StatelessWidget {
  const XtremeLuxuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CartProvider()..loadCart(),
        ),
      ],
      child: MaterialApp(
        title: 'Xtreme Luxury Collections',

        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          primaryColor: const Color(0xFFfcbd04),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Poppins',
          useMaterial3: true,
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFfcbd04),
            secondary: Color(0xFFfcbd04),
            surface: Colors.white,
            onPrimary: Color(0xFF15120b),
            onSurface: Color(0xFF15120b),
          ),
        ),

        initialRoute: '/',

        routes: {
          '/': (context) => const MainNavigationScreen(),
          '/cart': (context) => const CartScreen(),

          '/checkout': (context) => CheckoutScreen(
                cart: ModalRoute.of(context)!.settings.arguments as dynamic,
              ),

          '/orders': (context) => const OrdersScreen(),

          '/order-success': (context) => OrderSuccessScreen(
                order: ModalRoute.of(context)!.settings.arguments as dynamic,
              ),

          '/admin': (context) => const AdminDashboardScreen(),

          '/login': (context) => const LoginScreen(),
        },

        onGenerateRoute: (settings) {
          if (settings.name == '/order-detail') {
            final order = settings.arguments;
            return MaterialPageRoute(
              builder: (context) =>
                  OrderDetailScreen(order: order as dynamic),
            );
          }
          return null;
        },

        // ✅ SAFE UI WRAPPER
        builder: (context, child) {
          return InAppNotificationWidget(
            child: _AppBootstrap(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}

/// 🚀 SAFE BOOTSTRAP for Firebase Messaging
class _AppBootstrap extends StatefulWidget {
  final Widget child;

  const _AppBootstrap({required this.child});

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    // ✅ SAFE: runs AFTER first frame, avoids Android FCM race conditions
    Future.microtask(() async {
      if (_initialized) return;
      _initialized = true;

      try {
        await NotificationService().initialize();
        print("APP ID: ${Firebase.app().options.appId}");
        print("PROJECT: ${Firebase.app().options.projectId}");
      } catch (e) {
        debugPrint("❌ Notification init failed: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}