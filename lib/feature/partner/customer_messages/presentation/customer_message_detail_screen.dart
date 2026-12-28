import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common_widget/hero_page_header.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../model/customer_message_model.dart';

class CustomerMessageDetailScreen extends StatefulWidget {
  final CustomerMessageModel message;

  const CustomerMessageDetailScreen({super.key, required this.message});

  static Future<void> open(BuildContext context, {required CustomerMessageModel message}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CustomerMessageDetailScreen(message: message)),
    );
  }

  @override
  State<CustomerMessageDetailScreen> createState() => _CustomerMessageDetailScreenState();
}

class _CustomerMessageDetailScreenState extends State<CustomerMessageDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  final List<({String text, bool isMe, DateTime time})> _chats = [];

  @override
  void initState() {
    super.initState();
    _chats.add((text: widget.message.lastMessage, isMe: false, time: widget.message.timestamp));
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _sendReply() {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _chats.add((text: text, isMe: true, time: DateTime.now()));
      _replyController.clear();
    });
    ToastUtil.showSuccessMessage('Reply sent successfully'.tr);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: widget.message.customerName,
              subtitle: '${widget.message.customerPhone} · ${widget.message.storeName}',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(20.w),
                itemCount: _chats.length,
                itemBuilder: (_, index) {
                  final chat = _chats[index];
                  return Align(
                    alignment: chat.isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 6.h),
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      constraints: BoxConstraints(maxWidth: 260.w),
                      decoration: BoxDecoration(
                        color: chat.isMe ? primaryOrange : AppColorsTheme.cardBg(context),
                        borderRadius: BorderRadius.circular(16.r),
                        border: chat.isMe ? null : Border.all(color: AppColorsTheme.borderColor(context)),
                      ),
                      child: Text(
                        chat.text,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: chat.isMe ? Colors.white : AppColorsTheme.textMainColor(context),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Reply Bar
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
              color: AppColorsTheme.cardBg(context),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      style: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMainColor(context)),
                      decoration: InputDecoration(
                        hintText: 'Type your reply...'.tr,
                        hintStyle: TextStyle(fontSize: 13.sp, color: AppColorsTheme.textMutedColor(context)),
                        filled: true,
                        fillColor: AppColorsTheme.inputFill(context),
                        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: BorderSide(color: AppColorsTheme.borderColor(context)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: const BorderSide(color: primaryOrange),
                        ),
                      ),
                      onSubmitted: (_) => _sendReply(),
                    ),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  IconButton(
                    onPressed: _sendReply,
                    icon: const Icon(Icons.send_rounded, color: primaryOrange),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
