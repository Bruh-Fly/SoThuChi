import 'package:flutter/material.dart';
import 'category_group_icons.dart' as catalog;

class CategoryIcons {
  static String get defaultIconId => idFor(Icons.category_outlined);

  static List<IconData> get allIcons => {
    ...catalog.categoryIconGroups.values.expand((icons) => icons),
    ..._legacyIcons,
  }.toList(growable: false);

  static const List<IconData> _legacyIcons = [
    Icons.shopping_cart,
    Icons.restaurant,
    Icons.phone_android,
    Icons.videogame_asset,
    Icons.school,
    Icons.content_cut,
    Icons.directions_run,
    Icons.groups,
    Icons.directions_bus,
    Icons.checkroom,
    Icons.directions_car,
    Icons.local_bar,
    Icons.smoking_rooms,
    Icons.computer,
    Icons.flight,
    Icons.favorite,
    Icons.attach_money,
    Icons.card_giftcard,
    Icons.show_chart,
    Icons.store,
    Icons.account_balance_wallet,
    Icons.savings,
    Icons.redeem,
    Icons.more_horiz,
    Icons.category,
    Icons.shopping_bag,
    Icons.home,
    Icons.sports_soccer,
    Icons.work,
    Icons.pets,
    Icons.local_cafe,
    Icons.medical_services,
  ];

  static String idFor(IconData icon) => idForCodePoint(icon.codePoint);
  static String idForCodePoint(int codePoint) =>
      'material:${codePoint.toRadixString(16)}';

  static IconData getIcon(String id) {
    final codePoint = int.tryParse(id.split(':').last, radix: 16);
    if (codePoint != null) {
      for (final icon in allIcons) {
        if (icon.codePoint == codePoint) return icon;
      }
    }
    return Icons.category_outlined;
  }

  static List<String> getGroupIcons(String group) =>
      (catalog.categoryIconGroups[group] ?? const <IconData>[])
          .map(idFor)
          .toList(growable: false);

  static Map<String, IconData> get iconsById => {
    for (final icon in allIcons) idFor(icon): icon,
  };
}
