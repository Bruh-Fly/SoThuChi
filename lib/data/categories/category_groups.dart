import 'category_icons.dart';

class CategoryGroups {
  static const List<String> names = [
    'Giải trí',
    'Đồ ăn',
    'Mua sắm',
    'Cuộc sống',
    'Cá nhân',
    'Giáo dục',
    'Ngày hội',
    'Thể thao',
    'Văn phòng',
    'Đi lại',
    'Sức khỏe',
    'Tài chính',
    'Khác',
  ];

  static Map<String, List<String>> get iconIdsByGroup => {
    for (final name in names) name: CategoryIcons.getGroupIcons(name),
  };

  static List<String> getIcons(String group) =>
      iconIdsByGroup[group] ?? const <String>[];
}
