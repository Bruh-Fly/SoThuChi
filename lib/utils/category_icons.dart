import 'package:flutter/material.dart';

/// Icons supported by built-in and user-created categories.
/// Keeping these as constants lets release builds tree-shake Material Icons.
const List<IconData> supportedCategoryIcons = [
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

IconData categoryIconFromCodePoint(int codePoint) {
  for (final icon in supportedCategoryIcons) {
    if (icon.codePoint == codePoint) return icon;
  }
  return Icons.category;
}
