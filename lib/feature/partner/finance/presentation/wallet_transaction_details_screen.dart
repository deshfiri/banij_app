import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common_widget/accent_bar_card.dart';
import '../../../../common_widget/hero_page_header.dart';
import '../../../../common_widget/tone_badge_widget.dart';
import '../../../../constants/color.dart';
import '../../../../helpers/toast.dart';
import '../../../../helpers/ui_helpers.dart';
import '../../../../networks/api_access.dart';
import '../../../shared/dashboard/presentation/widgets/accent_strip_card.dart';
import '../model/wallet_transaction_detail_model.dart';
import '../model/wallet_transaction_model.dart';

const Color _credit = Color(0xFF10B981);
const Color _debit = Color(0xFFEF4444);

/// "Nov 24, 2026, 2:50 AM" for an ISO timestamp; other strings as they are.
String? _formatWhen(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final date = DateTime.tryParse(raw.trim());
  return date == null ? raw.trim() : DateFormat('MMM d, yyyy, h:mm a').format(date.toLocal());
}

String _humanize(String value) {
  final text = value.replaceAll(RegExp(r'[_-]+'), ' ').trim();
  return text.isEmpty ? value : text[0].toUpperCase() + text.substring(1);
}

/// Wallet › Statement › one movement (`GET /wallet/transactions/{id}`):
/// summary, the movement's details and its ledger entries. Opens straight
/// away with the statement row's data and fills in the rest when the
/// request returns.
class WalletTransactionDetailsScreen extends StatefulWidget {
  /// The statement row that was tapped.
  final WalletTransactionItemModel transaction;

  const WalletTransactionDetailsScreen({super.key, required this.transaction});

  static Future<void> open(BuildContext context, {required WalletTransactionItemModel transaction}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WalletTransactionDetailsScreen(transaction: transaction)),
    );
  }

  @override
  State<WalletTransactionDetailsScreen> createState() => _WalletTransactionDetailsScreenState();
}

class _WalletTransactionDetailsScreenState extends State<WalletTransactionDetailsScreen> {
  WalletTransactionDetailModel? _detail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// [showLoader] is false for pull-to-refresh, which keeps what is shown.
  Future<void> _load({bool showLoader = true}) async {
    final id = widget.transaction.id;
    if (id == null || id.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'This transaction has no reference to look up.';
      });
      return;
    }
    if (showLoader) setState(() => _isLoading = true);
    try {
      final detail = await walletTransactionDetailRxObj.fetchWalletTransactionDetail(id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _error = null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _copy(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    HapticFeedback.selectionClick();
    ToastUtil.showSuccessMessage('$label copied');
  }

  @override
  Widget build(BuildContext context) {
    // The detail's movement once loaded, else the statement row.
    final tx = _detail?.transaction ?? widget.transaction;
    final entries = _detail?.entries ?? const <WalletLedgerEntryModel>[];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColorsTheme.pageBackground(context),
        body: Column(
          children: [
            HeroPageHeader(
              title: 'Transaction details',
              subtitle: tx.description ?? tx.typeLabel ?? 'Wallet movement',
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryOrange,
                onRefresh: () => _load(showLoader: false),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = constraints.maxWidth > 760 ? (constraints.maxWidth - 720) / 2 : 16.w;
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(side, 18.h, side, 28.h),
                      children: [
                        _SummaryCard(tx: tx),
                        UIHelper.verticalSpace(16.h),
                        _MovementCard(tx: tx, paymentReference: _detail?.paymentReference, onCopy: _copy),
                        UIHelper.verticalSpace(16.h),
                        _LedgerCard(
                          entries: entries,
                          isLoading: _isLoading,
                          error: _error,
                          onRetry: _load,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Orange banner: money in / out, type, big signed amount, status, when and
/// the balance after it.
class _SummaryCard extends StatelessWidget {
  final WalletTransactionItemModel tx;

  const _SummaryCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isCredit = WalletAmountFormat.isCredit(tx.direction);
    final when = _formatWhen(tx.at);
    final status = tx.statusLabel ?? (tx.status == null ? null : _humanize(tx.status!));
    final (toneColor, _) = ToneBadge.styleFor(tx.statusTone);
    final balanceAfter = tx.balanceAfter?.formatted;

    return BrandHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(13.r),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                ),
                child: Icon(
                  isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
                  size: 22.sp,
                  color: Colors.white,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCredit ? 'Money in' : 'Money out',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    Text(
                      tx.typeLabel ?? tx.description ?? 'Transaction',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ],
                ),
              ),
              if (status != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7.w,
                        height: 7.w,
                        decoration: BoxDecoration(color: toneColor, shape: BoxShape.circle),
                      ),
                      UIHelper.horizontalSpace(5.w),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                          color: Color.lerp(toneColor, Colors.black, 0.25),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          UIHelper.verticalSpace(16.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              WalletAmountFormat.signed(direction: tx.direction, amount: tx.amount, credit: tx.credit, debit: tx.debit),
              style: TextStyle(
                fontSize: 30.sp,
                height: 1.1,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: Colors.white,
              ),
            ),
          ),
          if (when != null || balanceAfter != null) ...[
            UIHelper.verticalSpace(14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                if (when != null) _GlassChip(icon: Icons.schedule_rounded, text: when),
                if (balanceAfter != null) _GlassChip(icon: Icons.account_balance_wallet_outlined, text: 'Balance $balanceAfter'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _GlassChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: Colors.white),
          UIHelper.horizontalSpace(5.w),
          Text(text, style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}

/// "Movement": reference, type, status, amount, description, when, payment.
class _MovementCard extends StatelessWidget {
  final WalletTransactionItemModel tx;
  final String? paymentReference;
  final void Function(String label, String value) onCopy;

  const _MovementCard({required this.tx, required this.paymentReference, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final isCredit = WalletAmountFormat.isCredit(tx.direction);
    final status = tx.statusLabel ?? (tx.status == null ? null : _humanize(tx.status!));
    final rows = <Widget>[
      if (tx.reference != null)
        _DetailRow(
          label: 'Reference',
          value: tx.reference!,
          mono: true,
          onCopy: () => onCopy('Reference', tx.reference!),
        ),
      if (tx.typeLabel != null || tx.type != null)
        _DetailRow(label: 'Type', value: tx.typeLabel ?? _humanize(tx.type!)),
      if (status != null)
        _DetailRow(label: 'Status', valueWidget: ToneBadge(label: status, tone: tx.statusTone)),
      _DetailRow(
        label: 'Amount',
        value: WalletAmountFormat.signed(direction: tx.direction, amount: tx.amount, credit: tx.credit, debit: tx.debit),
        valueColor: isCredit ? _credit : _debit,
      ),
      if (tx.description != null) _DetailRow(label: 'Description', value: tx.description!),
      if (_formatWhen(tx.at) != null) _DetailRow(label: 'When', value: _formatWhen(tx.at)!),
      if (paymentReference != null)
        _DetailRow(
          label: 'Payment',
          value: paymentReference!,
          mono: true,
          onCopy: () => onCopy('Payment reference', paymentReference!),
        ),
      if (tx.source != null) _DetailRow(label: 'Source', value: _humanize(tx.source!)),
      if (tx.isCorrection == true && tx.reason != null) _DetailRow(label: 'Correction', value: tx.reason!),
    ];

    return AccentStripCard(
      accentColor: AccentStripCard.accentAt(0),
      padding: EdgeInsets.fromLTRB(14.w, 16.h, 16.w, 6.h),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccentCardTitle(icon: Icons.receipt_long_rounded, title: 'Movement'),
          UIHelper.verticalSpace(6.h),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context).withValues(alpha: 0.7)),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color? valueColor;
  final bool mono;
  final VoidCallback? onCopy;

  const _DetailRow({
    required this.label,
    this.value,
    this.valueWidget,
    this.valueColor,
    this.mono = false,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onCopy,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 11.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92.w,
              child: Text(
                label,
                style: TextStyle(fontSize: 12.sp, color: AppColorsTheme.textMutedColor(context)),
              ),
            ),
            UIHelper.horizontalSpace(10.w),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: valueWidget ??
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            value ?? '—',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              height: 1.35,
                              fontFamily: mono ? 'monospace' : null,
                              fontWeight: FontWeight.w700,
                              color: valueColor ?? AppColorsTheme.textMainColor(context),
                            ),
                          ),
                        ),
                        if (onCopy != null) ...[
                          UIHelper.horizontalSpace(6.w),
                          Icon(Icons.copy_rounded, size: 13.sp, color: primaryOrange),
                        ],
                      ],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ledger entries" with the note that entries are never edited; one row
/// per entry, or a loading / error / empty state.
class _LedgerCard extends StatelessWidget {
  final List<WalletLedgerEntryModel> entries;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  const _LedgerCard({required this.entries, required this.isLoading, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final Widget body;
    if (isLoading && entries.isEmpty) {
      body = Shimmer.fromColors(
        baseColor: AppColorsTheme.shimmerBase(context),
        highlightColor: AppColorsTheme.shimmerHighlight(context),
        child: Column(
          children: [
            for (var i = 0; i < 2; i++)
              Container(
                height: 46.h,
                margin: EdgeInsets.only(top: 10.h),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
              ),
          ],
        ),
      );
    } else if (error != null && entries.isEmpty) {
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, size: 18.sp, color: muted),
            UIHelper.horizontalSpace(8.w),
            Expanded(child: Text(error!, style: TextStyle(fontSize: 12.sp, color: muted, height: 1.35))),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    } else if (entries.isEmpty) {
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Text('No ledger entries for this movement.', style: TextStyle(fontSize: 12.sp, color: muted)),
      );
    } else {
      body = Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: AppColorsTheme.borderColor(context).withValues(alpha: 0.7)),
            _LedgerRow(entry: entries[i]),
          ],
        ],
      );
    }

    return AccentStripCard(
      accentColor: AccentStripCard.accentAt(2),
      padding: EdgeInsets.fromLTRB(14.w, 16.h, 16.w, 8.h),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccentCardTitle(
            icon: Icons.menu_book_rounded,
            title: 'Ledger entries',
            trailing: entries.isEmpty ? null : CountPill(label: '${entries.length}'),
          ),
          UIHelper.verticalSpace(8.h),
          // Full note (a card subtitle would cut it at two lines).
          Text(
            'Written once and never changed. A correction is a new entry pointing at this one.',
            style: TextStyle(fontSize: 11.sp, height: 1.4, color: muted),
          ),
          UIHelper.verticalSpace(4.h),
          body,
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  final WalletLedgerEntryModel entry;

  const _LedgerRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final muted = AppColorsTheme.textMutedColor(context);
    final amountText = WalletAmountFormat.signed(
      direction: entry.resolvedDirection,
      amount: entry.amount,
      credit: entry.credit,
      debit: entry.debit,
    );
    // The sign decides the colour, so an already-signed API amount is right
    // even when the direction is missing.
    final isCredit = amountText.startsWith('+');
    final meta = [
      if (_formatWhen(entry.at) != null) _formatWhen(entry.at)!,
      if (entry.accountLabel != null) _humanize(entry.accountLabel!),
    ].join(' · ');

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.reference ?? 'Entry',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: AppColorsTheme.textMainColor(context),
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Text(meta, style: TextStyle(fontSize: 11.sp, color: muted)),
                ],
                if (entry.isCorrection && entry.correctsReference != null) ...[
                  UIHelper.verticalSpace(3.h),
                  Text(
                    'Corrects ${entry.correctsReference}',
                    style: TextStyle(fontSize: 11.sp, fontStyle: FontStyle.italic, color: muted),
                  ),
                ],
              ],
            ),
          ),
          UIHelper.horizontalSpace(10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amountText,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w900,
                  color: isCredit ? _credit : _debit,
                ),
              ),
              if (entry.balanceAfter?.formatted != null) ...[
                UIHelper.verticalSpace(3.h),
                Text(
                  'Balance after ${entry.balanceAfter!.formatted}',
                  style: TextStyle(fontSize: 10.5.sp, color: muted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
