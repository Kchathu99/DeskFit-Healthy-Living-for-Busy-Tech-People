import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'format.dart';
import 'theme.dart';

extension Pal on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get card => Theme.of(this).colorScheme.surface;
  Color get soft => isDark ? const Color(0xFF223A2F) : kGreenSoft;
  Color get peach => isDark ? const Color(0xFF3B2E22) : kPeach;
  Color get line => isDark ? const Color(0xFF2F4338) : const Color(0xFFE5E0D2);
  Color get accent => isDark ? const Color(0xFF7FD3A6) : kGreen;
  Color get ink => Theme.of(this).colorScheme.onSurface;
  Color get muted => ink.withValues(alpha: 0.62);
}

TextStyle hint(BuildContext c, [double size = 12.5]) =>
    TextStyle(fontSize: size, color: c.muted, height: 1.4);

void toast(BuildContext c, String m) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));
}

class AppCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(18);
    return Material(
      color: color ?? context.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(
          color: color == null ? context.line : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class GroupCard extends StatelessWidget {
  final List<Widget> children;
  const GroupCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(height: 1, indent: 16, endIndent: 16, color: context.line),
        );
      }
      rows.add(children[i]);
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: rows),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          if (action != null)
            InkWell(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  action!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
    ),
  );
}

class Pill extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? bg, fg;
  final bool outlined;
  const Pill(
    this.text, {
    super.key,
    this.icon,
    this.bg,
    this.fg,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = fg ?? context.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : (bg ?? context.soft),
        borderRadius: BorderRadius.circular(99),
        border: outlined ? Border.all(color: context.line) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: outlined ? context.muted : color,
            ),
          ),
        ],
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color? bg, fg;
  final double size;
  const IconBadge(this.icon, {super.key, this.bg, this.fg, this.size = 40});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: bg ?? context.soft,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, size: size * 0.5, color: fg ?? context.accent),
  );
}

class NavRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle, trailing;
  final VoidCallback? onTap;
  final Color? iconBg, iconFg, titleColor;
  const NavRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconBg,
    this.iconFg,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconBadge(icon, bg: iconBg, fg: iconFg, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: hint(context, 12)),
                ],
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(trailing!, style: hint(context, 12)),
              ),
            Icon(Icons.chevron_right, size: 20, color: context.muted),
          ],
        ),
      ),
    );
  }
}

class SwitchRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null) Text(subtitle!, style: hint(context, 12)),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy, tonal;
  final Color? bg, fg;
  const AppButton(
    this.label, {
    super.key,
    this.icon,
    this.onPressed,
    this.busy = false,
    this.tonal = false,
    this.bg,
    this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final style = tonal
        ? FilledButton.styleFrom(
            backgroundColor: context.soft,
            foregroundColor: context.accent,
          )
        : (bg != null
              ? FilledButton.styleFrom(backgroundColor: bg, foregroundColor: fg)
              : null);
    return FilledButton(
      style: style,
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, size: 18),
                ],
              ],
            ),
    );
  }
}

class ProgressRing extends StatelessWidget {
  final double value, size, stroke;
  final Color? color, track;
  final Widget? child;
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    this.stroke = 10,
    this.color,
    this.track,
    this.child,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _RingPainter(
        math.max(0.0, math.min(1.0, value)),
        stroke,
        color ?? context.accent,
        track ?? context.soft,
      ),
      child: Center(child: child),
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double value, stroke;
  final Color color, track;
  _RingPainter(this.value, this.stroke, this.color, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p);
    if (value > 0) {
      p.color = color;
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, p);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.value != value || o.color != color || o.track != track;
}

class AppSegmented extends StatelessWidget {
  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;
  const AppSegmented({
    super.key,
    required this.options,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: context.soft,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (var i = 0; i < options.length; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == index ? context.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  options[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                    color: i == index ? context.accent : context.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class WeekStrip extends StatelessWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  const WeekStrip({super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final d = DateTime(
                  selected.year,
                  selected.month,
                  selected.day - (selected.weekday - 1) + i,
                );
                final on = sameDay(d, selected);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(d),
                  child: Column(
                    children: [
                      Text(letters[i], style: hint(context, 11)),
                      const SizedBox(height: 6),
                      Container(
                        width: 38,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: on ? kGreen : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${d.day}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: on ? Colors.white : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class BarData {
  final String top, bottom;
  final double value;
  final bool highlight;
  const BarData(
    this.value, {
    this.top = '',
    this.bottom = '',
    this.highlight = false,
  });
}

class BarChart extends StatelessWidget {
  final List<BarData> bars;
  final double height;
  const BarChart({super.key, required this.bars, this.height = 120});

  @override
  Widget build(BuildContext context) {
    final gap = bars.length > 10 ? 1.5 : 6.0;
    return SizedBox(
      height: height + 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final b in bars)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (b.top.isNotEmpty) Text(b.top, style: hint(context, 10)),
                  const SizedBox(height: 4),
                  Container(
                    height: math.max(4.0, b.value * height),
                    margin: EdgeInsets.symmetric(horizontal: gap),
                    decoration: BoxDecoration(
                      color: b.highlight ? kOrange : context.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 14,
                    child: Text(b.bottom, style: hint(context, 11)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class SubScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? bottom;
  const SubScreen({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      actions: actions,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: children,
            ),
          ),
          if (bottom != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: bottom,
            ),
        ],
      ),
    ),
  );
}

/// Soft placeholder used where a photo would go.
class Visual extends StatelessWidget {
  final IconData icon;
  final double height;
  final double radius;
  const Visual(this.icon, {super.key, this.height = 180, this.radius = 18});

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [context.soft, context.peach],
      ),
    ),
    child: Center(
      child: Icon(icon, size: height * 0.38, color: context.accent),
    ),
  );
}

class ThumbIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  const ThumbIcon(this.icon, {super.key, this.size = 56});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.soft,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: context.accent, size: size * 0.46),
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String yes = 'Confirm',
  String no = 'Cancel',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(no)),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return r ?? false;
}

Future<String?> askPassword(
  BuildContext context, {
  required String title,
  required String body,
  String action = 'Continue',
}) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body),
          const SizedBox(height: 12),
          TextField(
            controller: c,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, c.text),
          child: Text(action),
        ),
      ],
    ),
  );
}
