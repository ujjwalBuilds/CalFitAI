import 'package:flutter/material.dart';
import 'dart:io';
import '../services/gemini_food_service.dart';
import '../widgets/edit_food_dialog.dart';

class ResultsScreen extends StatefulWidget {
  final File imageFile;
  final FoodAnalysisResult analysisResult;

  const ResultsScreen({
    super.key,
    required this.imageFile,
    required this.analysisResult,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late FoodAnalysisResult _currentResult;

  @override
  void initState() {
    super.initState();
    _currentResult = widget.analysisResult;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        // Made entire page scrollable
        child: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Log Food',
        style: TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.favorite_border, color: Colors.black),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Food image with labels - Square layout
        _buildFoodImageSection(),

        // Restaurant info
        _buildRestaurantInfo(),

        // Nutrition summary
        _buildNutritionSummary(),

        // Health score
        _buildHealthScore(),

        // Ingredients list - No longer in Expanded
        _buildIngredientsList(),

        // Action buttons
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildFoodImageSection() {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.width - 32, // Square aspect ratio
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Food image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              widget.imageFile,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // Food labels overlay - Better positioned
          ..._buildFoodLabels(),
        ],
      ),
    );
  }

  List<Widget> _buildFoodLabels() {
    final foods = _currentResult.foods;

    // More strategic positioning based on common food layouts
    final positions = [
      const Offset(30, 40), // Top left
      const Offset(220, 50), // Top right
      const Offset(50, 150), // Middle left
      const Offset(200, 130), // Middle right
      const Offset(120, 200), // Center bottom
      const Offset(40, 240), // Bottom left
    ];

    return List.generate(
      foods.length > 6 ? 6 : foods.length,
      (index) => Positioned(
        left: positions[index].dx,
        top: positions[index].dy,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            foods[index].name,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantInfo() {
    // Get dish name from Gemini analysis
    String dishName = 'Salad';
    if (_currentResult.foods.isNotEmpty) {
      // If there are multiple foods, create a combined name
      if (_currentResult.foods.length > 1) {
        final mainFoods = _currentResult.foods.take(2).map((f) => f.name).join(' & ');
        dishName = mainFoods;
      } else {
        dishName = _currentResult.foods.first.name;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            // Wrap the Column in Expanded
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dishName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour >= 12 ? 'PM' : 'AM'}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8), // Optional: Add some spacing
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min, // Make the row take minimum space
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                  iconSize: 18,
                ),
                const Text(
                  '1',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle_outline, color: Colors.grey),
                  iconSize: 18,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionSummary() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNutritionItem(
            icon: Icons.local_fire_department,
            value: '${_currentResult.totalNutrition.calories.toInt()}kcal',
            label: 'Calories',
            color: Colors.orange,
          ),
          _buildNutritionItem(
            icon: Icons.grain,
            value: '${_currentResult.totalNutrition.carbs.toInt()}g',
            label: 'Carbs',
            color: Colors.blue,
          ),
          _buildNutritionItem(
            icon: Icons.fitness_center,
            value: '${_currentResult.totalNutrition.protein.toInt()}g',
            label: 'Protein',
            color: Colors.purple,
          ),
          _buildNutritionItem(
            icon: Icons.opacity,
            value: '${_currentResult.totalNutrition.fat.toInt()}g',
            label: 'Fats',
            color: Colors.yellow,
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () => _showEditDialog(),
              icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildHealthScore() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.favorite, color: Colors.green, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Health Score',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            '${_currentResult.healthScore}/10',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 100,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _currentResult.healthScore / 10,
              child: Container(
                decoration: BoxDecoration(
                  color: _currentResult.healthScore <= 6 ? Colors.red : Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text(
                'Ingredients',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  onPressed: () => _showEditDialog(),
                  icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
        // Changed from Expanded ListView to Column
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: _currentResult.foods.asMap().entries.map((entry) {
              return _buildIngredientItem(entry.value, entry.key);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientItem(FoodItem food, int index) {
    // Better icon mapping based on food names
    IconData getIconForFood(String foodName) {
      final name = foodName.toLowerCase();
      if (name.contains('egg')) return Icons.egg_outlined;
      if (name.contains('meat') || name.contains('beef') || name.contains('chicken') || name.contains('pork')) return Icons.lunch_dining;
      if (name.contains('fish') || name.contains('salmon') || name.contains('tuna')) return Icons.set_meal;
      if (name.contains('rice') || name.contains('noodle') || name.contains('pasta')) return Icons.rice_bowl;
      if (name.contains('vegetable') || name.contains('broccoli') || name.contains('carrot') || name.contains('onion')) return Icons.eco;
      if (name.contains('mushroom')) return Icons.park;
      if (name.contains('cheese') || name.contains('milk') || name.contains('yogurt')) return Icons.breakfast_dining;
      if (name.contains('bread') || name.contains('toast')) return Icons.bakery_dining;
      if (name.contains('fruit') || name.contains('apple') || name.contains('banana')) return Icons.apple;
      if (name.contains('soup') || name.contains('broth')) return Icons.soup_kitchen;
      return Icons.restaurant; // Default icon
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              getIconForFood(food.name),
              size: 20,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              food.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '${(food.calories * 4).toInt()}g',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextButton.icon(
                onPressed: () => _showEditDialog(),
                icon: const Icon(Icons.tune, color: Colors.blue),
                label: const Text(
                  'Fix Results',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation1, animation2) {
        return Container(); // Empty container
      },
      transitionBuilder: (context, animation1, animation2, child) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation1, curve: Curves.elasticOut),
          ),
          child: EditFoodDialog(
            analysisResult: _currentResult,
            onSave: (updatedResult) {
              setState(() {
                _currentResult = updatedResult;
              });
            },
          ),
        );
      },
    );
  }
}
