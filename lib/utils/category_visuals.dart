import 'package:flutter/material.dart';

// Ce fichier associe des icônes et des images à chaque catégorie pour un design plus riche.

IconData getIconForCategory(String? category) {
  switch (category) {
    case 'Permaculture':
      return Icons.eco_rounded;
    case 'Apiculture':
      return Icons.hive_rounded;
    case 'Jardinage':
      return Icons.local_florist_rounded;
    case 'Élevage':
      return Icons.pets_rounded;
    case 'Conservation':
      return Icons.inventory_2_rounded;
    case 'Boulangerie':
      return Icons.bakery_dining_rounded;
    case 'Produits Laitiers':
      return Icons.icecream_rounded;
    case 'Récolte':
      return Icons.shopping_basket_rounded;
    case 'Artisanat':
      return Icons.construction_rounded;
    default:
      return Icons.article_rounded;
  }
}

// Associe une image à chaque catégorie pour un design premium.
String getImagePathForCategory(String? category) {
  final String categoryName = category?.toLowerCase().replaceAll(' ', '_').replaceAll("\'", "") ?? 'default';
  return 'assets/images/${categoryName}.jpg'; // Exemple: 'assets/images/permaculture.jpg'
}
