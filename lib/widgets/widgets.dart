import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Charcoal rounded card, as used throughout the reference.
class BCard extends StatelessWidget {
  const BCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? BColors.surface,
    borderRadius: BorderRadius.circular(BRadius.card),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

enum PillTone { lime, olive, outline, muted }

/// Pill chip: lime = selected, olive = done, outline = tag, muted = idle.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.tone = PillTone.muted, this.onTap, this.icon, this.dense = false});
  final String label;
  final PillTone tone;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (tone) {
      PillTone.lime => (BColors.lime, BColors.limeInk, Colors.transparent),
      PillTone.olive => (BColors.olive, BColors.oliveInk, Colors.transparent),
      PillTone.outline => (Colors.transparent, BColors.text, BColors.outline),
      PillTone.muted => (BColors.surfaceHigh, BColors.muted, Colors.transparent),
    };
    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: dense ? 12 : 16, vertical: dense ? 6 : 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
              Text(
                label,
                maxLines: 1,
                style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: dense ? 12 : 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
    child: Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
        if (trailing != null) DefaultTextStyle.merge(style: Theme.of(context).textTheme.bodySmall, child: trailing!),
      ],
    ),
  );
}

/// Lime calorie ring.
class RingGauge extends StatelessWidget {
  const RingGauge({super.key, required this.progress, required this.center, this.size = 132});
  final double progress; // 0..1+ (over target shows a full ring)
  final Widget center;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => CustomPaint(painter: _RingPainter(v), child: child),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(size * 0.14),
          child: FittedBox(fit: BoxFit.scaleDown, child: center),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final track = Paint()
      ..color = BColors.surfaceHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final arc = Paint()
      ..color = BColors.lime
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (v > 0) canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * v, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v;
}

/// Thin labelled progress bar for one macro.
class MacroBar extends StatelessWidget {
  const MacroBar({super.key, required this.label, required this.value, required this.target, required this.color});
  final String label;
  final double value;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = target <= 0 ? 0.0 : (value / target).clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              style: const TextStyle(color: BColors.text, fontSize: 15, fontWeight: FontWeight.w700),
              children: [
                TextSpan(text: value.round().toString()),
                TextSpan(
                  text: ' / ${target}g',
                  style: const TextStyle(color: BColors.muted, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(BRadius.pill),
          child: LinearProgressIndicator(value: p, minHeight: 6, color: color, backgroundColor: BColors.surfaceHigh),
        ),
      ],
    );
  }
}

/// Small rounded stat tile (the "4.9 Rating" boxes in the reference).
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label});
  final String value, label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: BoxDecoration(color: BColors.surfaceHigh, borderRadius: BorderRadius.circular(14)),
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, maxLines: 1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

/// Lime round "+" button.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onTap, this.tooltip = 'Add'});
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: BColors.lime,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox.square(dimension: 34, child: Icon(Icons.add, color: BColors.limeInk, size: 20)),
      ),
    ),
  );
}

// ---------------- responsive helpers ----------------

/// Breakpoints in logical pixels (dp). Phones range ~320–430 wide.
abstract final class Breakpoints {
  static const compact = 360.0; // below this: small phones (e.g. 320 dp)
  static const maxContent = 600.0; // tablets/foldables: centre a phone-width column
}

/// Centres content and caps its width so tablets and unfolded foldables
/// show a readable column instead of stretched cards.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.maxWidth = Breakpoints.maxContent});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Lays tiles out in one row when there is room, otherwise wraps into rows
/// of two. Keeps stat tiles legible on 320 dp phones and with large text.
class TileRow extends StatelessWidget {
  const TileRow({super.key, required this.children, this.minTileWidth = 76, this.gap = 8});
  final List<Widget> children;
  final double minTileWidth;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final n = children.length;
      final fitsOneRow = (c.maxWidth - gap * (n - 1)) / n >= minTileWidth * scale;
      final perRow = fitsOneRow ? n : 2;
      final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final ch in children) SizedBox(width: w.floorToDouble(), child: ch)],
      );
    },
  );
}

/// A scroll view whose child is at least as tall as the screen, so layouts
/// built with Spacer still work on tall phones yet scroll on short ones
/// (small phones, landscape, large font settings).
/// Note: IntrinsicHeight means no LayoutBuilder may sit inside [child].
class FillScroll extends StatelessWidget {
  const FillScroll({super.key, required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: (c.maxHeight - padding.vertical).clamp(0, double.infinity)),
        child: IntrinsicHeight(child: child),
      ),
    ),
  );
}

/// Page padding that keeps a phone-width column centred on wide screens
/// while the scroll view itself stays full-width (so you can scroll anywhere).
EdgeInsets pagePadding(BuildContext context, {double top = 12, double bottom = 24}) {
  final w = MediaQuery.sizeOf(context).width;
  final side = w < Breakpoints.compact ? 14.0 : 20.0;
  final extra = ((w - Breakpoints.maxContent) / 2).clamp(0.0, double.infinity);
  return EdgeInsets.fromLTRB(side + extra, top, side + extra, bottom);
}
