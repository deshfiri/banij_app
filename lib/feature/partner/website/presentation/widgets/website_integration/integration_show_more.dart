import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../../constants/color.dart';
import '../../controllers/integration_show_more_controller.dart';

/// The first five rows, then "Show all (n)".
class IntegrationShowMore extends StatelessWidget {
  final int count;
  final Widget Function(int index) builder;

  const IntegrationShowMore({super.key, required this.count, required this.builder});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => IntegrationShowMoreController(),
      child: _ShowMoreList(count: count, builder: builder),
    );
  }
}

/// The rows shown so far, divided, and the Show all / Show less toggle.
class _ShowMoreList extends StatelessWidget {
  final int count;
  final Widget Function(int index) builder;

  const _ShowMoreList({required this.count, required this.builder});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<IntegrationShowMoreController>();
    final all = controller.showAll;
    final shown = controller.shownOf(count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < shown; i++) ...[
          if (i > 0) Divider(height: 20.h, color: AppColorsTheme.borderColor(context)),
          builder(i),
        ],
        if (controller.canExpand(count))
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: TextButton.icon(
              onPressed: controller.toggle,
              icon: Icon(all ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 18.sp),
              label: Text(all ? 'Show less'.tr : '${'Show all'.tr} ($count)'),
              style: TextButton.styleFrom(foregroundColor: primaryOrange),
            ),
          ),
      ],
    );
  }
}
