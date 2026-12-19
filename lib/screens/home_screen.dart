import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/auth_errors.dart';

import '../data/app_session.dart';
import '../data/firestore_store.dart';
import '../models/food_item.dart';
import '../models/food_order.dart';
import '../widgets/cart_button.dart';
import 'cart_screen.dart';
import 'confirmation_screen.dart';
import 'details_screen.dart';
import 'menu_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String email;

  final Future<void> Function() onLogout;

  final FirestoreStore? store;

  const HomeScreen({
    super.key,
    required this.email,
    required this.onLogout,
    this.store,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final session = AppSession(email: widget.email, store: widget.store);
  late final orderStream = widget.store?.watchOrders();
  int selectedIndex = 0;
  bool isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    saveProfile();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('login successful!')));
    });
  }

  Future<void> saveProfile() async {
    try {
      await widget.store?.saveProfile(widget.email);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to sync profile. Checkout will retry.'),
        ),
      );
    }
  }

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

  Future<void> logout() async {
    if (isLoggingOut) return;
    setState(() {
      isLoggingOut = true;
    });
    try {
      await widget.onLogout();
      // AuthGate removes this session and its routes after Firebase signs out.
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to log out. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      MenuScreen(onSelect: openDetails),
      if (orderStream == null)
        OrdersScreen(orders: session.orders)
      else
        StreamBuilder<List<FoodOrder>>(
          stream: orderStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Unable to load orders. Try again later.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return OrdersScreen(orders: snapshot.data!);
          },
        ),
      ProfileScreen(
        email: session.email,
        onLogout: logout,
        isLoggingOut: isLoggingOut,
      ),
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
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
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
