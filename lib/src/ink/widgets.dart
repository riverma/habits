/// Ink components. No shadows, no animation, no hover: every control is
/// visible and labelled at rest; pressed and chosen are an instant inversion;
/// disabled and invalid use a dashed edge instead of a faded one.
library;

import 'package:flutter/material.dart'
    show InputDecoration, Material, MaterialType, TextField;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../strings.dart';
import 'icons.dart';
import 'theme.dart';
import 'tokens.dart';

// ---------------------------------------------------------------- edges ----

class _EdgePainter extends CustomPainter {
  _EdgePainter(this.color, this.width, this.radius, this.dashed);
  final Color color;
  final double width, radius;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(width / 2),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    if (!dashed) {
      canvas.drawRRect(rrect, paint);
      return;
    }
    final path = Path()..addRRect(rrect);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, (d + 6).clamp(0, m.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_EdgePainter o) =>
      o.color != color ||
      o.width != width ||
      o.radius != radius ||
      o.dashed != dashed;
}

/// A filled box with a solid or dashed edge.
class InkBox extends StatelessWidget {
  const InkBox({
    super.key,
    required this.fill,
    required this.edge,
    this.width = InkStroke.control,
    this.radius = InkRadius.s,
    this.dashed = false,
    this.padding = EdgeInsets.zero,
    this.constraints = const BoxConstraints(),
    this.child,
  });
  final Color? fill;
  final Color edge;
  final double width, radius;
  final bool dashed;
  final EdgeInsetsGeometry padding;
  final BoxConstraints constraints;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _EdgePainter(edge, width, radius, dashed),
    child: Container(
      constraints: constraints,
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    ),
  );
}

class InkRule extends StatelessWidget {
  const InkRule({super.key, this.strong = false});
  final bool strong;
  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    return Container(
      height: strong ? InkStroke.control : InkStroke.rule,
      color: strong ? p.border : p.rule,
    );
  }
}

// ------------------------------------------------------------ pressable ----

class _AltIntent extends Intent {
  const _AltIntent();
}

/// Tap, long-press, keyboard activation (Enter/Space), optional Delete or
/// Backspace action, a visible 3px focus ring, and an instant pressed state.
class InkPressable extends StatefulWidget {
  const InkPressable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.onAlt,
    this.semanticLabel,
    this.radius = InkRadius.s,
    this.selected,
  });

  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback? onTap, onLongPress, onAlt;

  /// When set, replaces the descendants' text as the spoken label.
  final String? semanticLabel;
  final double radius;
  final bool? selected;

  @override
  State<InkPressable> createState() => _InkPressableState();
}

class _InkPressableState extends State<InkPressable> {
  bool _pressed = false, _focused = false;

  bool get _enabled => widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    Widget core = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.builder(context, _pressed && _enabled),
          if (_focused)
            Positioned(
              left: -5,
              top: -5,
              right: -5,
              bottom: -5,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _EdgePainter(
                    p.border,
                    InkStroke.focus,
                    widget.radius + 4,
                    false,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    core = FocusableActionDetector(
      enabled: _enabled,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      shortcuts: widget.onAlt == null
          ? const {}
          : const {
              SingleActivator(LogicalKeyboardKey.backspace): _AltIntent(),
              SingleActivator(LogicalKeyboardKey.delete): _AltIntent(),
            },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
        _AltIntent: CallbackAction<_AltIntent>(
          onInvoke: (_) {
            widget.onAlt?.call();
            return null;
          },
        ),
      },
      child: core,
    );
    return Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      customSemanticsActions: widget.onAlt == null
          ? null
          : {CustomSemanticsAction(label: S.subtractOne): widget.onAlt!},
      child: core,
    );
  }
}

// -------------------------------------------------------------- buttons ----

enum InkButtonKind { normal, primary, quiet, danger }

class InkButton extends StatelessWidget {
  const InkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = InkButtonKind.normal,
    this.glyph,
    this.wide = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final InkButtonKind kind;
  final InkGlyph? glyph;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    final enabled = onPressed != null;
    return InkPressable(
      onTap: onPressed,
      builder: (context, pressed) {
        final primary = kind == InkButtonKind.primary;
        final danger = kind == InkButtonKind.danger;
        // Pressed is a pure inversion of the resting state.
        final inverted = primary ? !pressed : pressed;
        // Danger rests filled in faded red; pressed inverts to an outline.
        final fill = danger
            ? (pressed ? p.canvas : p.danger)
            : inverted
            ? p.selected
            : (primary ? p.canvas : null);
        final fg = !enabled
            ? p.secondary
            : danger
            ? (pressed ? p.danger : p.onDanger)
            : inverted
            ? p.onSelected
            : p.body;
        final label = Text(
          this.label,
          textAlign: TextAlign.center,
          style: t.uiStrong.copyWith(
            color: fg,
            decoration: kind == InkButtonKind.quiet
                ? TextDecoration.underline
                : TextDecoration.none,
            decorationColor: fg,
          ),
        );
        return InkBox(
          fill: enabled && kind != InkButtonKind.quiet || pressed ? fill : null,
          edge: kind == InkButtonKind.quiet && !pressed && enabled
              ? const Color(0x00000000)
              : (danger && enabled ? p.danger : p.border),
          dashed: !enabled,
          padding: const EdgeInsets.symmetric(
            horizontal: InkSpace.s4,
            vertical: InkSpace.s2,
          ),
          constraints: BoxConstraints(minHeight: inkHit, minWidth: inkHit),
          child: Row(
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (glyph != null) ...[
                InkIcon(glyph!, color: fg, size: 22),
                const SizedBox(width: InkSpace.s2),
              ],
              Flexible(child: label),
            ],
          ),
        );
      },
    );
  }
}

class InkIconButton extends StatelessWidget {
  const InkIconButton({
    super.key,
    required this.glyph,
    required this.label,
    required this.onPressed,
    this.quiet = false,
  });
  final InkGlyph glyph;
  final String label;
  final VoidCallback? onPressed;

  /// Header actions use the secondary gray so they stay unobtrusive.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final enabled = onPressed != null;
    return InkPressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => InkBox(
        fill: pressed ? p.selected : null,
        edge: p.border,
        dashed: !enabled,
        constraints: const BoxConstraints.tightFor(
          width: inkHit,
          height: inkHit,
        ),
        child: Center(
          child: InkIcon(
            glyph,
            color: !enabled
                ? p.secondary
                : pressed
                ? p.onSelected
                : quiet
                ? p.secondary
                : p.body,
          ),
        ),
      ),
    );
  }
}

class InkChip extends StatelessWidget {
  const InkChip({
    super.key,
    required this.label,
    required this.chosen,
    required this.onPressed,
  });
  final String label;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return InkPressable(
      onTap: onPressed,
      selected: chosen,
      radius: InkRadius.pill,
      builder: (context, pressed) {
        final on = chosen != pressed;
        final fg = on ? p.onSelected : p.body;
        return InkBox(
          fill: on ? p.selected : null,
          edge: p.border,
          radius: InkRadius.pill,
          padding: const EdgeInsets.symmetric(horizontal: InkSpace.s4),
          constraints: const BoxConstraints(
            minHeight: inkHit,
            minWidth: inkHit,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chosen) ...[
                InkIcon(InkGlyph.check, color: fg, size: 20),
                const SizedBox(width: InkSpace.s2),
              ],
              Flexible(
                child: Text(label, style: t.uiStrong.copyWith(color: fg)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class InkSwitch extends StatelessWidget {
  const InkSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return InkPressable(
      onTap: () => onChanged(!value),
      selected: value,
      semanticLabel: S.switchSemantics(label, value),
      builder: (context, pressed) {
        final on = value != pressed;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: inkHit),
          child: Row(
            children: [
              Expanded(child: Text(label, style: t.ui)),
              const SizedBox(width: InkSpace.s3),
              Text(value ? S.on : S.off, style: t.uiStrong),
              const SizedBox(width: InkSpace.s3),
              InkBox(
                fill: on ? p.selected : null,
                edge: p.border,
                radius: InkRadius.pill,
                constraints: const BoxConstraints.tightFor(
                  width: 56,
                  height: 32,
                ),
                child: Align(
                  alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? p.onSelected : p.border,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------- containers ----

class InkCard extends StatelessWidget {
  const InkCard({super.key, required this.child, this.sunk = false});
  final Widget child;
  final bool sunk;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    return InkBox(
      fill: sunk ? p.sunk : null,
      edge: p.rule,
      width: sunk ? 0 : InkStroke.rule,
      radius: InkRadius.m,
      padding: const EdgeInsets.all(InkSpace.s4),
      child: child,
    );
  }
}

/// In-page message: never slides in, never times out.
class InkNotice extends StatelessWidget {
  const InkNotice({
    super.key,
    required this.message,
    this.glyph = InkGlyph.check,
    this.actions = const [],
  });
  final String message;
  final InkGlyph glyph;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return Semantics(
      liveRegion: true,
      container: true,
      child: InkBox(
        fill: p.sunk,
        edge: p.border,
        width: InkStroke.control,
        radius: InkRadius.m,
        padding: const EdgeInsets.all(InkSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: InkIcon(glyph, color: p.body, size: 22),
                ),
                const SizedBox(width: InkSpace.s3),
                Expanded(
                  child: Text(message, style: t.ui.copyWith(height: 1.45)),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: InkSpace.s3),
              Wrap(
                spacing: InkSpace.s3,
                runSpacing: InkSpace.s3,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- field ----

/// Text field: the label is always visible above it; hint below; invalid is a
/// dashed edge plus a hint in words (no red).
class InkField extends StatefulWidget {
  const InkField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.hint,
    this.invalid = false,
    this.autofocus = false,
    this.placeholder,
  });
  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? hint, placeholder;
  final bool invalid, autofocus;

  @override
  State<InkField> createState() => _InkFieldState();
}

class _InkFieldState extends State<InkField> {
  final _node = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(() => setState(() => _focused = _node.hasFocus));
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: t.label),
        const SizedBox(height: InkSpace.s1 + 2),
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkBox(
              fill: null,
              edge: p.border,
              dashed: widget.invalid,
              padding: const EdgeInsets.symmetric(horizontal: InkSpace.s3),
              constraints: const BoxConstraints(minHeight: inkHit),
              child: Material(
                type: MaterialType.transparency,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _node,
                    autofocus: widget.autofocus,
                    onChanged: widget.onChanged,
                    style: t.ui,
                    cursorColor: p.body,
                    cursorWidth: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: t.ui.copyWith(color: p.secondary),
                    ),
                  ),
                ),
              ),
            ),
            if (_focused)
              Positioned(
                left: -5,
                top: -5,
                right: -5,
                bottom: -5,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EdgePainter(
                      p.border,
                      InkStroke.focus,
                      InkRadius.s + 4,
                      false,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.hint != null) ...[
          const SizedBox(height: InkSpace.s1 + 2),
          Text(widget.hint!, style: t.caption),
        ],
      ],
    );
  }
}

/// A square checkbox; the whole row it sits in is the tap target.
class InkCheckbox extends StatelessWidget {
  const InkCheckbox({super.key, required this.checked});
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    return InkBox(
      fill: checked ? p.selected : null,
      edge: p.border,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      child: checked
          ? Center(child: InkIcon(InkGlyph.check, color: p.onSelected, size: 20))
          : null,
    );
  }
}
