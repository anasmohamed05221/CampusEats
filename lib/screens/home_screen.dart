import 'package:flutter/material.dart';

import '../data/app_session.dart';
import '../models/food_item.dart';
import '../models/food_order.dart';
import '../widgets/cart_button.dart';
import 'cart_screen.dart';
import 'confirmation_screen.dart';
import 'details_screen.dart';
import 'login_screen.dart';
import 'menu_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String email;

  const HomeScreen({super.key, this.email = 'student@example.com'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final session = AppSession(email: widget.email);
  int selectedIndex = 0;

  Future<void> openDetails(FoodItem item) async {
    final order = await Navigator.push<FoodOrder>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(item: item, session: session),
      ),
    );
    if (!mounted) return;
    setState(() {}); // Refresh the cart badge after returning.
    if (order != null) await showConfirmation(order);
  }

  Future<void> openCart() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final order = await Navigator.push<FoodOrder>(
      context,
      MaterialPageRoute(builder: (context) => CartScreen(session: session)),
    );
    if (!mounted) return;
    setState(() {});
    if (order != null) await showConfirmation(order);
  }

  Future<void> showConfirmation(FoodOrder order) async {
    final viewOrders = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => ConfirmationScreen(order: order)),
    );
    if (!mounted) return;
    setState(() {
      selectedIndex = viewOrders == true ? 1 : 0;
    });
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      MenuScreen(onSelect: openDetails),
      OrdersScreen(orders: session.orders),
      ProfileScreen(email: session.email, onLogout: logout),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        centerTitle: false,
        titleSpacing: 24,
        title: selectedIndex == 0
            ? Image.asset(
                'assets/branding/campuseats-lockup-white.png',
                height: 40,
                fit: BoxFit.contain,
                alignment: Alignment.centerLeft,
                semanticLabel: 'CampusEats',
              )
            : Text(selectedIndex == 1 ? 'My orders' : 'My profile'),
        actions: [
          CartButton(count: session.itemCount, onPressed: openCart),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
