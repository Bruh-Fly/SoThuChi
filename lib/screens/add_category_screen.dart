import 'package:flutter/material.dart';
import '../data/categories/category_colors.dart';
import '../data/categories/category_icons.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../widgets/category/category_color_picker.dart';
import '../widgets/category/category_icon.dart';
import '../widgets/category/category_icon_picker.dart';

class AddCategoryScreen extends StatefulWidget {
  final CategoryModel? category;
  final CategoryType type;

  const AddCategoryScreen({
    super.key,
    this.category,
    this.type = CategoryType.expense,
  });

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  late final TextEditingController _nameController;
  late CategoryType _type;
  late String _iconId;
  late String _colorHex;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _type = widget.category?.type ?? widget.type;
    _iconId =
        widget.category?.iconId ??
        CategoryIcons.idFor(Icons.shopping_bag_outlined);
    _colorHex = widget.category?.colorHex ?? CategoryColors.allColors[7].hex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Vui lòng nhập tên danh mục.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await CategoryService.save(
        CategoryModel(
          id: widget.category?.id ?? CategoryService.newId(),
          name: name,
          type: _type,
          iconId: _iconId,
          colorHex: _colorHex,
          sortOrder: widget.category?.sortOrder ?? 0,
          isDefault: widget.category?.isDefault ?? false,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.message?.toString() ?? 'Tên danh mục không hợp lệ.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Không thể lưu danh mục. Vui lòng thử lại.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: const Color(0xffffdf40),
      foregroundColor: Colors.black,
      centerTitle: true,
      leadingWidth: 72,
      leading: TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text(
          'Hủy',
          style: TextStyle(color: Colors.black, fontSize: 16),
        ),
      ),
      title: Text(
        widget.category == null ? 'Thêm danh mục' : 'Sửa danh mục',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      actions: [
        IconButton(
          tooltip: 'Lưu danh mục',
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check, size: 28),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: SegmentedButton<CategoryType>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: CategoryType.expense,
                label: Text('Chi tiêu'),
              ),
              ButtonSegment(
                value: CategoryType.income,
                label: Text('Thu nhập'),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (value) => setState(() => _type = value.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
          child: Row(
            children: [
              CategoryIcon(
                iconId: _iconId,
                colorHex: _colorHex,
                size: 54,
                iconSize: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  maxLength: 30,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  decoration: InputDecoration(
                    hintText: 'Vui lòng nhập tên danh mục',
                    errorText: _error,
                    counterText: '',
                    filled: true,
                    fillColor: const Color(0xffeeeeee),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Màu sắc',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17),
                ),
              ),
              CategoryColorPicker(
                selectedColor: _colorHex,
                onColorSelected: (value) => setState(() => _colorHex = value),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 24, bottom: 2),
                child: Text(
                  'Biểu tượng',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17),
                ),
              ),
              CategoryIconPicker(
                selectedIconId: _iconId,
                selectedColor: CategoryColors.getColor(_colorHex),
                onIconSelected: (value) => setState(() => _iconId = value),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
