import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class PaginationPage extends BaseComponentsPage {
  const PaginationPage({super.key});

  @override
  State<PaginationPage> createState() => _PaginationPageState();
}

class _PaginationPageState extends BaseComponentsPageState<PaginationPage> {
  SDGAWidgetSize _size = SDGAWidgetSize.medium;
  bool _disabled = false;
  int _currentPage = 1;
  int _total = 99;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SDGAPagination(
            currentPage: _currentPage,
            totalPageCount: _total,
            size: _size,
            onPageChange: _disabled
                ? null
                : (page) => setState(() => _currentPage = page),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          buildHintText(l10n.paginationStatus(_currentPage, _total)),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAWidgetSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSelectionProperty(
        title: l10n.paginationTotal,
        value: '$_total',
        values: const [1, 5, 10, 99],
        getText: (item) => '$item',
        onSelected: (item) => setState(() {
          _total = item;
          if (_currentPage > item) _currentPage = item;
        }),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
    ];
  }
}
