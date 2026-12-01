import 'package:flutter/material.dart';

/// Extension для преобразования строкового кода иконки в IconData
extension IconCodeExtension on String {
  IconData get toIconData {
    return _iconMap[this] ?? Icons.category;
  }

  static const Map<String, IconData> _iconMap = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'shopping_bag': Icons.shopping_bag,
    'movie': Icons.movie,
    'favorite': Icons.favorite,
    'more_horiz': Icons.more_horiz,
    'shopping_cart': Icons.shopping_cart,
    'flight': Icons.flight,
    'home': Icons.home,
    'work': Icons.work,
    'school': Icons.school,
    'fitness_center': Icons.fitness_center,
    'local_cafe': Icons.local_cafe,
    'local_gas_station': Icons.local_gas_station,
    'local_pharmacy': Icons.local_pharmacy,
    'sports_esports': Icons.sports_esports,
    'pets': Icons.pets,
    'category': Icons.category,
  };

  /// Список всех доступных иконок для выбора в UI
  static List<MapEntry<String, IconData>> get availableIcons {
    return _iconMap.entries.toList();
  }
}

/// ✅ НОВОЕ: Extension для обратного преобразования IconData → строка
extension IconDataToCodeExtension on IconData {
  String get toIconCode {
    for (final entry in IconCodeExtension._iconMap.entries) {
      if (entry.value == this) return entry.key;
    }
    return 'category';
  }
}