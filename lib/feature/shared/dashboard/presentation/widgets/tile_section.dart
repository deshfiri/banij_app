import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/color.dart';
import '../../../../../helpers/ui_helpers.dart';
import 'accent_strip_card.dart';
import 'dashboard_card_decoration.dart';
import 'quick_access_section_widget.dart';

/// A titled group of shortcut tiles, as on the All Modules screen: the
/// dashboard's section header, then the tiles (usually [QuickAccessTile]s)
/// in a strip card ([AccentStripCard]), [columns] to a row. Used by All
/// Modules and the Finance and Business tabs.
class TileSection extends StatelessWidget {
  final String title;
  final List<Widget> tiles;

  /// Colour of the strip down the card's left side.
  final Color accentColor;
  final int columns;

  const TileSection({
    super.key,
    required this.title,
    required this.tiles,
    this.accentColor = primaryOrange,
    this.columns = 3,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var i = 0; i < tiles.length; i += columns) tiles.sublist(i, math.min(i + columns, tiles.length)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardSectionHeader(title: title),
        UIHelper.verticalSpace(10.h),
        AccentStripCard(
          accentColor: accentColor,
          radius: DashboardCardDecoration.homeRadius,
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
          child: Column(
            children: [
              for (var r = 0; r < rows.length; r++) ...[
                if (r > 0) UIHelper.verticalSpace(10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A short last row keeps the column width, so its tiles
                    // line up with the row above.
                    for (var c = 0; c < columns; c++)
                      Expanded(child: c < rows[r].length ? rows[r][c] : const SizedBox.shrink()),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
