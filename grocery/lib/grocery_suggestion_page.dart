import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class GrocerySuggestionPage extends StatefulWidget {
  const GrocerySuggestionPage({super.key});

  @override
  State<GrocerySuggestionPage> createState() => _GrocerySuggestionPageState();
}

class _GrocerySuggestionPageState extends State<GrocerySuggestionPage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final List<GroceryItem> _items = [];
  final List<GroceryItem> _suggestions = [];
  bool _isLoading = false;
  late final AnimationController _animationController;

  final Map<String, List<String>> _relatedItems = {
    'milk': ['cereal', 'cookies', 'coffee', 'chocolate', 'honey'],
    'bread': ['butter', 'jam', 'eggs', 'cheese', 'nutella'],
    'pasta': ['tomato sauce', 'cheese', 'olive oil', 'garlic', 'basil'],
    'rice': ['beans', 'vegetables', 'soy sauce', 'chicken', 'curry'],
    'chicken': ['rice', 'vegetables', 'spices', 'olive oil', 'lemon'],
    'tomatoes': ['lettuce', 'cucumber', 'onion', 'olive oil', 'mozzarella'],
    'eggs': ['bread', 'cheese', 'bacon', 'butter', 'vegetables'],
    'cheese': ['bread', 'wine', 'grapes', 'crackers', 'nuts'],
    'coffee': ['milk', 'sugar', 'cookies', 'cream', 'chocolate'],
    'fruits': ['yogurt', 'honey', 'cereal', 'nuts', 'ice cream'],
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAnimatedAppBar(),
      body: AnimationLimiter(
        child: Stack(
          children: [
            _buildBackground(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: AnimationConfiguration.toStaggeredList(
                  duration: const Duration(milliseconds: 375),
                  childAnimationBuilder: (widget) => SlideAnimation(
                    horizontalOffset: 50.0,
                    child: FadeInAnimation(
                      child: widget,
                    ),
                  ),
                  children: [
                    _buildWelcomeText(),
                    const SizedBox(height: 20),
                    _buildSearchField(),
                    const SizedBox(height: 20),
                    _buildItemsList(),
                  ],
                ),
              ),
            ),
            if (_isLoading) _buildLoadingOverlay(),
          ],
        ),
      ),
      floatingActionButton: _buildAnimatedFAB(),
    );
  }

  PreferredSizeWidget _buildAnimatedAppBar() {
    return AppBar(
      elevation: 0,
      title: DefaultTextStyle(
        style: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        child: AnimatedTextKit(
          animatedTexts: [
            ColorizeAnimatedText(
              'Smart Grocery',
              textStyle: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              colors: [
                Colors.white,
                Colors.green.shade200,
                Colors.green.shade100,
                Colors.white,
              ],
            ),
          ],
          isRepeatingAnimation: true,
        ),
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green, Colors.green.shade300],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.green.withOpacity(0.1),
            Colors.white,
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        'What\'s on your shopping list today? 🛒',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Add items to your list...',
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: const Icon(Icons.shopping_cart, color: Colors.green),
          suffixIcon: IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.green),
            onPressed: _addItem,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
        onSubmitted: (_) => _addItem(),
      ),
    );
  }

  Widget _buildItemsList() {
    return Expanded(
      child: _items.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                return _buildAnimatedGroceryItem(index);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: Colors.green.shade300,
          ),
          const SizedBox(height: 20),
          Shimmer.fromColors(
            baseColor: Colors.green.shade300,
            highlightColor: Colors.green.shade100,
            child: Text(
              'Your shopping list is empty',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedGroceryItem(int index) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).animate(_animationController),
      child: ListTile(
        title: Text(_items[index].name.capitalize()),
        subtitle: Text(_items[index].category),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shopping_cart,
              size: 50,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedFAB() {
    return FloatingActionButton.extended(
      onPressed: _showSmartSuggestions,
      icon: const Icon(Icons.lightbulb_outline),
      label: Text(
        'Smart Tips',
        style: GoogleFonts.poppins(),
      ),
      backgroundColor: Colors.green,
    );
  }

  void _showSuggestionsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.lightbulb_outline, color: Colors.amber),
            const SizedBox(width: 10),
            Text(
              'Suggested Items',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: _suggestions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_basket_outlined, 
                           size: 50, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'Add more items to get suggestions!',
                        style: GoogleFonts.poppins(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getCategoryColor(_suggestions[index].category),
                          child: Icon(_getCategoryIcon(_suggestions[index].category)),
                        ),
                        title: Text(
                          _suggestions[index].name.capitalize(),
                          style: GoogleFonts.poppins(),
                        ),
                        subtitle: Text(
                          'Goes well with your items',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_circle_outline, 
                                         color: Colors.green),
                          onPressed: () {
                            setState(() {
                              _items.add(_suggestions[index]);
                              _suggestions.removeAt(index);
                            });
                            Navigator.pop(context);
                            _showSmartSuggestions();
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  void _addItem() {
    if (_searchController.text.isNotEmpty) {
      setState(() {
        _items.add(GroceryItem(
          name: _searchController.text.toLowerCase(),
          category: _getCategoryForItem(_searchController.text.toLowerCase()),
        ));
        _searchController.clear();
      });
    }
  }

  String _getCategoryForItem(String item) {
    final Map<String, String> categories = {
      'milk': 'Dairy',
      'cheese': 'Dairy',
      'bread': 'Bakery',
      'pasta': 'Grains',
      'rice': 'Grains',
      'chicken': 'Meat',
      'tomatoes': 'Produce',
      // Add more mappings
    };
    return categories[item] ?? 'Other';
  }

  void _showSmartSuggestions() {
    setState(() => _isLoading = true);
    
    _suggestions.clear();
    if (_items.isNotEmpty) {
      final lastItem = _items.last;
      if (_relatedItems.containsKey(lastItem.name)) {
        for (var suggestion in _relatedItems[lastItem.name]!) {
          if (!_items.any((element) => element.name == suggestion)) {
            _suggestions.add(GroceryItem(
              name: suggestion,
              category: _getCategoryForItem(suggestion),
            ));
          }
        }
      }
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() => _isLoading = false);
      _showSuggestionsDialog();
    });
  }

  void _showLoading() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 1), () {
      setState(() => _isLoading = false);
    });
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'dairy': return Colors.blue;
      case 'bakery': return Colors.brown;
      case 'grains': return Colors.orange;
      case 'meat': return Colors.red;
      case 'produce': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'dairy': return Icons.egg;
      case 'bakery': return Icons.bakery_dining;
      case 'grains': return Icons.grain;
      case 'meat': return Icons.restaurant_menu;
      case 'produce': return Icons.eco;
      default: return Icons.shopping_basket;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

class GroceryItem {
  final String name;
  final String category;

  GroceryItem({
    required this.name,
    required this.category,
  });
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
} 