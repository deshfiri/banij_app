import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/hero_search_field.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../../customers/presentation/widgets/customer_placeholder.dart';
import 'controllers/customer_messages_controller.dart';
import 'customer_message_detail_screen.dart';
import 'widgets/customer_message_card.dart';

class CustomerMessagesScreen extends StatelessWidget {
  const CustomerMessagesScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CustomerMessagesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CustomerMessagesController(),
      child: const _CustomerMessagesView(),
    );
  }
}

class _CustomerMessagesView extends StatelessWidget {
  const _CustomerMessagesView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomerMessagesController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Customer Messages'.tr,
              subtitle: 'Inquiries, chats & support messages'.tr,
              onBack: () => Navigator.pop(context),
            ),
            UIHelper.verticalSpace(14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: HeroSearchField(
                controller: c.searchController,
                hintText: 'Search messages, name or phone'.tr,
                onChanged: c.setSearch,
                onCleared: c.clearSearch,
              ),
            ),
            UIHelper.verticalSpace(12.h),
            const Expanded(child: _MessagesList()),
          ],
        ),
      ),
    );
  }
}

class _MessagesList extends StatelessWidget {
  const _MessagesList();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CustomerMessagesController>();
    final messages = c.messages;

    if (c.isLoading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: primaryOrange));
    }

    return RefreshIndicator(
      color: primaryOrange,
      onRefresh: c.refresh,
      child: messages.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                c.isFiltered
                    ? CustomerPlaceholder(
                        icon: Icons.search_off_rounded,
                        title: 'No messages found'.tr,
                        message: 'Try another search query.'.tr,
                        actionLabel: 'Clear filters'.tr,
                        actionIcon: Icons.filter_alt_off_rounded,
                        onAction: c.clearSearch,
                      )
                    : CustomerPlaceholder(
                        icon: Icons.forum_outlined,
                        title: 'No messages yet'.tr,
                        message: 'Customer inquiries and chat messages will appear here.'.tr,
                      ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 28.h),
              itemCount: messages.length,
              separatorBuilder: (_, _) => UIHelper.verticalSpace(10.h),
              itemBuilder: (_, i) {
                final msg = messages[i];
                return CustomerMessageCard(
                  key: ValueKey(msg.id),
                  message: msg,
                  accentColor: AccentStripCard.accentAt(i),
                  onTap: () => CustomerMessageDetailScreen.open(context, message: msg),
                );
              },
            ),
    );
  }
}
