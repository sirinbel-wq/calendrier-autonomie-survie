import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class SeasonCard extends StatelessWidget {
  final String season;
  final VoidCallback onTap;

  const SeasonCard({super.key, required this.season, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (season) {
      case 'Printemps':
        color = Colors.green.shade300;
        break;
      case 'Été':
        color = Colors.orange.shade300;
        break;
      case 'Automne':
        color = Colors.brown.shade300;
        break;
      case 'Hiver':
        color = Colors.blue.shade200;
        break;
      default:
        color = AppColors.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 120,
          height: 80,
          alignment: Alignment.center,
          child: Text(
            season,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
