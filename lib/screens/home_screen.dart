import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rent_me_lao/screens/history_screen.dart';
import '../providers/rental_provider.dart';
import '../widgets/product_card.dart';
import 'add_store_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  static const Color dustyPink = Color(0xFFD291BC);

  final List<Widget> _pages = [
    const HomeBody(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Rent-Me Lao', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: dustyPink,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _pages),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddStoreScreen())),
              backgroundColor: dustyPink,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: dustyPink,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  final List<String> categories = ['All', 'Gadget', 'Clothing', 'Shoes'];
  int selectedCategoryIndex = 0;
  static const Color dustyPink = Color(0xFFD291BC);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final isSelected = selectedCategoryIndex == index;
              return GestureDetector(
                onTap: () => setState(() => selectedCategoryIndex = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(color: isSelected ? dustyPink : Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Center(child: Text(categories[index], style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold))),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: Consumer<RentalProvider>(
            builder: (context, provider, child) {
              final items = provider.items;
              final filteredItems = selectedCategoryIndex == 0 ? items : items.where((item) => item.category == categories[selectedCategoryIndex]).toList();
              if (filteredItems.isEmpty) return const Center(child: Text('No products found'));
              return GridView.builder(
                padding: const EdgeInsets.all(15),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 15, mainAxisSpacing: 15),
                itemCount: filteredItems.length,
                itemBuilder: (context, index) => ProductCard(product: filteredItems[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}
