import 'package:flutter/material.dart';
import 'recipe_list_screen.dart';

class RecipeTimeScreen extends StatelessWidget {
  const RecipeTimeScreen({super.key});

  List<String> _getOptions() {
    return [
      "5-10 min",
      "10-20 min",
      "20-30 min",
      "30-45 min",
      "45-60 min",
      "> 1 hr",
    ];
  }

  String _mapTimeToValue(String option) {
    switch (option) {
      case "5-10 min":
        return "5-10 min";

      case "10-20 min":
        return "10-20 min";

      case "20-30 min":
        return "20-30 min";

      case "30-45 min":
        return "30-45 min";

      case "45-60 min":
        return "45-60 min";

      case "> 1 hr":
        return "> 1 hr";

      default:
        return option.toLowerCase().replaceAll(" ", "_");
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = _getOptions();

    return Scaffold(
      backgroundColor: const Color(0xffF5F5F5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          "Recipe Time",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: options.length,
        itemBuilder: (context, index) {
          final option = options[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              title: Text(
                option,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.black,
              ),
              onTap: () {
                final timeValue = _mapTimeToValue(option);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecipeListScreen(
                      category: "time",
                      value: timeValue,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}