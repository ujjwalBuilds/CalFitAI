import 'package:flutter/material.dart';
import '../services/gemini_food_service.dart';

class EditFoodDialog extends StatefulWidget {
  final FoodAnalysisResult analysisResult;
  final Function(FoodAnalysisResult) onSave;

  const EditFoodDialog({
    super.key,
    required this.analysisResult,
    required this.onSave,
  });

  @override
  State<EditFoodDialog> createState() => _EditFoodDialogState();
}

class _EditFoodDialogState extends State<EditFoodDialog> {
  late TextEditingController _caloriesController;
  late TextEditingController _carbsController;
  late TextEditingController _proteinController;
  late TextEditingController _fatController;

  @override
  void initState() {
    super.initState();
    _caloriesController = TextEditingController(text: widget.analysisResult.totalNutrition.calories.toInt().toString());
    _carbsController = TextEditingController(text: widget.analysisResult.totalNutrition.carbs.toInt().toString());
    _proteinController = TextEditingController(text: widget.analysisResult.totalNutrition.protein.toInt().toString());
    _fatController = TextEditingController(text: widget.analysisResult.totalNutrition.fat.toInt().toString());
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _carbsController.dispose();
    _proteinController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20), // Add padding to prevent overflow
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8, // Limit max height
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Important: Don't take full height
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  const Text(
                    'Edit Food Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const Text(
              'Customize Health Activity',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 20),

            // Edit fields - Wrapped in SingleChildScrollView for overflow protection
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildEditField(
                      icon: Icons.local_fire_department,
                      label: 'Calories',
                      controller: _caloriesController,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 20),
                    _buildEditField(
                      icon: Icons.grain,
                      label: 'Carb',
                      controller: _carbsController,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 20),
                    _buildEditField(
                      icon: Icons.fitness_center,
                      label: 'Protein',
                      controller: _proteinController,
                      color: Colors.purple,
                    ),
                    const SizedBox(height: 20),
                    _buildEditField(
                      icon: Icons.opacity,
                      label: 'Fat',
                      controller: _fatController,
                      color: Colors.yellow,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Save button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(20),
              height: 50,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Bottom info - Simplified to prevent overflow
            // Padding(
            //   padding: const EdgeInsets.only(bottom: 20),
            //   child: Text(
            //     'Age: 24 years, Goal: Lose Weight',
            //     style: TextStyle(
            //       color: Colors.grey[500],
            //       fontSize: 12,
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required Color color,
  }) {
    return Row(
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
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label:',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintStyle: TextStyle(color: Colors.grey[400]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _saveChanges() {
    final updatedNutrition = NutritionData(
      calories: double.tryParse(_caloriesController.text) ?? 0,
      carbs: double.tryParse(_carbsController.text) ?? 0,
      protein: double.tryParse(_proteinController.text) ?? 0,
      fat: double.tryParse(_fatController.text) ?? 0,
    );

    final updatedResult = FoodAnalysisResult(
      foods: widget.analysisResult.foods,
      totalNutrition: updatedNutrition,
      healthScore: widget.analysisResult.healthScore,
      analysis: widget.analysisResult.analysis,
    );

    widget.onSave(updatedResult);
    Navigator.pop(context);
  }
}
