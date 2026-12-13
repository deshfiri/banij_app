import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../dashboard/presentation/widgets/dashboard_card_decoration.dart';
import 'auth_components.dart';

/// Dashboard-style card for a sign-in form section: the dashboard card
/// surface, an optional tinted-icon heading ([icon] + [title], with an
/// optional [subtitle]) and the section's [child].
class AuthSectionCard extends StatelessWidget {
  final IconData? icon;
  final String? title;
  final String? subtitle;
  final Widget child;

  const AuthSectionCard({super.key, this.icon, this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: DashboardCardDecoration.of(context, radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            AuthSectionHeader(icon: icon ?? Icons.info_outline_rounded, title: title!, subtitle: subtitle),
            SizedBox(height: 16.h),
          ],
          child,
        ],
      ),
    );
  }
}
