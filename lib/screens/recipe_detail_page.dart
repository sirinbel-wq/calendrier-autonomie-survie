import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:calendrier_autonomie/models/recipe.dart';
import 'package:calendrier_autonomie/utils/category_visuals.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final seasonalTheme = seasonalThemes[getSeason(DateTime.now())]!;
    final imagePath = getImagePathForCategory(recipe.category);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 300.0,
            floating: false,
            pinned: true,
            stretch: true,
            backgroundColor: seasonalTheme.primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(recipe.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white, shadows: [Shadow(blurRadius: 10.0)])),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade400),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0.0, 0.8),
                        end: Alignment(0.0, 0.0),
                        colors: <Color>[Color(0x60000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text(recipe.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                    avatar: Icon(getIconForCategory(recipe.category)),
                    backgroundColor: seasonalTheme.colorScheme.secondary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 24),
                  Text('Instructions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: seasonalTheme.primaryColor)),
                  const SizedBox(height: 12),
                  Text(recipe.content, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
