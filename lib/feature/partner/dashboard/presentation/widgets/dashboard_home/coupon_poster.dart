import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../constants/image_const.dart';
import '../../../../../shared/dashboard/presentation/widgets/dashboard_card_decoration.dart';
import '../../../../website/model/website_coupon_model.dart';

/// Poppins SemiBold itself, from assets/fonts. The app's text theme carries
/// only Poppins Regular, and bold text made from it looks thick at this size.
TextStyle _semiBold(double size, {double height = 1.2, Color color = Colors.white}) => TextStyle(
      fontFamily: GoogleFonts.poppins(fontWeight: FontWeight.w600).fontFamily,
      fontWeight: FontWeight.w600,
      fontSize: size,
      height: height,
      letterSpacing: 0,
      color: color,
    );

/// A coupon as an orange gift-box poster: the discount in raised letters,
/// what it is for, the minimum order, the time left and Edit Now. The
/// artwork has no text of its own; all of it comes from [coupon].
///
/// Laid out once at [_width] × [_height] and scaled as one picture, so the
/// text keeps its place beside the artwork on every screen. The sizes in
/// this file are on that canvas, without `.w` / `.sp`.
class CouponPoster extends StatelessWidget {
  static const double _width = 336;
  static const double _height = 170;

  /// The part left of the gift box.
  static const double _textWidth = 162;

  final WebsiteCouponModel coupon;

  /// The current time, ticking every second.
  final ValueListenable<DateTime> clock;
  final VoidCallback onEdit;

  const CouponPoster({super.key, required this.coupon, required this.clock, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(DashboardCardDecoration.homeRadius.r);

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: DashboardCardDecoration.homeShadow(context)),
      child: ClipRRect(
        borderRadius: radius,
        child: AspectRatio(
          aspectRatio: _width / _height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(couponPosterImage, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
              FittedBox(
                child: MediaQuery.withNoTextScaling(
                  child: SizedBox(width: _width, height: _height, child: _content()),
                ),
              ),
              // The whole poster is the button; Edit Now alone would be a
              // small target.
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onEdit),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: SizedBox(
          width: _textWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _shrinkToFit(_RaisedText(coupon.offerText)),
              const SizedBox(height: 6),
              Text(
                coupon.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _semiBold(12),
              ),
              const SizedBox(height: 1),
              _shrinkToFit(
                Text(
                  coupon.minOrderText,
                  style: TextStyle(fontSize: 10, height: 1.3, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ),
              const SizedBox(height: 7),
              // Its own layer: the raised letters are not redrawn each second.
              RepaintBoundary(child: _shrinkToFit(_TimeLeft(expiresAt: coupon.expiresAt, clock: clock))),
              const SizedBox(height: 7),
              _shrinkToFit(const _EditNowPill()),
            ],
          ),
        ),
      ),
    );
  }

  /// One line that shrinks rather than being cut or reaching the artwork.
  Widget _shrinkToFit(Widget child) =>
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);
}

/// White letters standing out of the poster: a gold rim, gold sides going
/// down to the right, and a shadow underneath.
class _RaisedText extends StatelessWidget {
  static const double _depth = 2.4;
  static const int _sideLayers = 6;

  final String text;

  const _RaisedText(this.text);

  TextStyle get _style => _semiBold(40, height: 1.1);

  Widget _layer(Offset offset, TextStyle style) =>
      Transform.translate(offset: offset, child: Text(text, maxLines: 1, style: style));

  TextStyle _outline(Color color, double width) => _style.copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Padding(
        // Room for the sides.
        padding: const EdgeInsets.only(right: _depth),
        child: Stack(
          children: [
            _layer(
              const Offset(_depth, _depth),
              _style.copyWith(
                color: const Color(0xFF8F3F08),
                shadows: const [Shadow(color: Color(0x8C7A2F00), offset: Offset(1, 3), blurRadius: 6)],
              ),
            ),
            for (var i = _sideLayers; i > 0; i--)
              _layer(
                Offset(_depth * i / _sideLayers, _depth * i / _sideLayers),
                _outline(Color.lerp(const Color(0xFFF2B04A), const Color(0xFFA9540F), i / _sideLayers)!, 2),
              ),
            _layer(Offset.zero, _outline(const Color(0xFFFFD98C), 1.6)),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              // The light catches the top half; the lower half starts in shade.
              shaderCallback: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Colors.white, Color(0xFFDDE0E6), Colors.white],
                stops: [0, 0.52, 0.54, 0.80],
              ).createShader,
              child: Text(text, maxLines: 1, style: _style.copyWith(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "02d : 14h : 34m : 11s" on a glass pill.
class _TimeLeft extends StatelessWidget {
  static const double _fontSize = 10.5;

  /// Fits any two digits. Poppins digits differ in width, so without a fixed
  /// slot the pill would change size every second.
  static const double _numberWidth = _fontSize * 1.38;

  final DateTime expiresAt;
  final ValueListenable<DateTime> clock;

  const _TimeLeft({required this.expiresAt, required this.clock});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.30), Colors.white.withValues(alpha: 0.16)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 0.7),
      ),
      child: ValueListenableBuilder<DateTime>(
        valueListenable: clock,
        builder: (_, now, _) {
          final time = expiresAt.difference(now);
          final left = time.isNegative ? Duration.zero : time;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.schedule_rounded, size: 11, color: Colors.white),
              const SizedBox(width: 3),
              ..._part(left.inDays, 'coupon_unit_days'),
              _separator,
              ..._part(left.inHours % 24, 'coupon_unit_hours'),
              _separator,
              ..._part(left.inMinutes % 60, 'coupon_unit_minutes'),
              _separator,
              ..._part(left.inSeconds % 60, 'coupon_unit_seconds'),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _part(int value, String unit) => [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _numberWidth),
          child: Text(
            value.toString().padLeft(2, '0'),
            textAlign: TextAlign.right,
            style: _semiBold(_fontSize),
          ),
        ),
        Text(unit.tr, style: _quiet),
      ];

  static Widget get _separator => Padding(
        padding: const EdgeInsets.only(right: 1.5),
        child: Text(' :', style: _quiet),
      );

  static TextStyle get _quiet =>
      TextStyle(fontSize: _fontSize, height: 1.2, color: Colors.white.withValues(alpha: 0.85));
}

/// The white Edit Now button, drawn with a raised lower edge.
class _EditNowPill extends StatelessWidget {
  /// The deep orange of the artwork.
  static const Color _ink = Color(0xFFD95B12);

  const _EditNowPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 25,
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFF7F4F2)],
        ),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(color: Color(0x59803200), offset: Offset(0, 4), blurRadius: 6),
          BoxShadow(color: Color(0xFFE6D5CA), offset: Offset(0, 1.6)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Edit Now'.tr, style: _semiBold(11, color: _ink)),
          const SizedBox(width: 5),
          const Icon(Icons.arrow_forward_rounded, size: 13, color: _ink),
        ],
      ),
    );
  }
}
