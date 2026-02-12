import 'package:example/example.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class BadgePage extends BaseComponentsPage {
  const BadgePage({super.key});

  @override
  State<BadgePage> createState() => _BadgePageState();
}

class _BadgePageState extends BaseComponentsPageState<BadgePage> {
  int? _count = 5;
  SDGATagColor _color = SDGATagColor.error;
  // @override
  // bool get wrapWithFill => false;
  @override
  Widget buildContent() {
    return SDGABadge(
      count: _count,
      color: _color,
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      _buildCountProperty(),
      _buildColorProperty(),
    ];
  }

  Widget _buildCountProperty() {
    return buildSelectionProperty(
      title: 'Count',
      value: _getCountLabel(_count),
      values: [null, 0, 1, 5, 9, 10, 15, 99],
      getText: (item) => _getCountLabel(item),
      onSelected: (item) => setState(() => _count = item),
    );
  }

  String _getCountLabel(int? count) {
    if (count == null) return 'Empty (null)';
    return count.toString();
  }

  Widget _buildColorProperty() {
    return buildSelectionProperty(
      title: 'Color',
      value: _color.name,
      values: SDGATagColor.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _color = item),
    );
  }
}
