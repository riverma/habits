/// Ink Design System tokens (https://ink-design.riverma.com/), v1.0.0.
///
/// Grays only, no shadows, no motion, no hover states. Two modes (Paper and
/// Night), each in a softened and a full-range variant. Values for spacing,
/// radii and type sizes are not published by the site, so they are chosen
/// here to match its rules (7:1 text, 48px targets, never below weight 400).
library;

import 'package:flutter/widgets.dart';

class InkPalette {
  const InkPalette({
    required this.canvas,
    required this.sunk,
    required this.body,
    required this.secondary,
    required this.mark,
    required this.rule,
    required this.border,
    required this.selected,
    required this.onSelected,
    required this.night,
  });

  final Color canvas; // --surface-canvas
  final Color sunk; // --surface-sunk
  final Color body; // --text-body (headings too)
  final Color secondary; // --text-secondary
  final Color mark; // --mark-muted (idle marks, never type)
  final Color rule; // --rule
  final Color border; // --border-control
  final Color selected; // --selected-fill
  final Color onSelected; // --on-selected
  final bool night;

  static const paper = InkPalette(
    canvas: Color(0xFFEEEEEE),
    sunk: Color(0xFFDDDDDD),
    body: Color(0xFF111111),
    secondary: Color(0xFF444444),
    mark: Color(0xFF777777),
    rule: Color(0xFF999999),
    border: Color(0xFF111111),
    selected: Color(0xFF111111),
    onSelected: Color(0xFFEEEEEE),
    night: false,
  );

  static const night_ = InkPalette(
    canvas: Color(0xFF111111),
    sunk: Color(0xFF222222),
    body: Color(0xFFEEEEEE),
    secondary: Color(0xFFBBBBBB),
    mark: Color(0xFF777777),
    rule: Color(0xFF555555),
    border: Color(0xFFEEEEEE),
    selected: Color(0xFFEEEEEE),
    onSelected: Color(0xFF111111),
    night: true,
  );

  static const paperFull = InkPalette(
    canvas: Color(0xFFFFFFFF),
    sunk: Color(0xFFDDDDDD),
    body: Color(0xFF000000),
    secondary: Color(0xFF444444),
    mark: Color(0xFF777777),
    rule: Color(0xFF999999),
    border: Color(0xFF000000),
    selected: Color(0xFF000000),
    onSelected: Color(0xFFFFFFFF),
    night: false,
  );

  static const nightFull = InkPalette(
    canvas: Color(0xFF000000),
    sunk: Color(0xFF222222),
    body: Color(0xFFFFFFFF),
    secondary: Color(0xFFCCCCCC),
    mark: Color(0xFF777777),
    rule: Color(0xFF555555),
    border: Color(0xFFFFFFFF),
    selected: Color(0xFFFFFFFF),
    onSelected: Color(0xFF000000),
    night: true,
  );

  static InkPalette of({required bool night, required bool full}) =>
      night ? (full ? nightFull : night_) : (full ? paperFull : paper);
}

/// Spacing scale (--space-1 .. --space-9).
class InkSpace {
  static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 24.0;
  static const s6 = 32.0, s7 = 48.0, s8 = 64.0, s9 = 96.0;
}

class InkRadius {
  static const s = 6.0, m = 10.0, pill = 999.0;
}

class InkStroke {
  static const rule = 1.0; // rules, cards
  static const control = 2.0; // anything you touch
  static const focus = 3.0; // focus ring
}

/// Minimum touch target (--hit).
const inkHit = 48.0;

const _book = 'Lora';
const _ui = 'AtkinsonHyperlegibleNext';

TextStyle _style(
  String family,
  double size,
  double wght,
  double height,
  Color color,
) => TextStyle(
  fontFamily: family,
  fontFamilyFallback: const ['NotoSansJP'],
  fontSize: size,
  fontWeight: wght >= 600 ? FontWeight.w700 : FontWeight.w500,
  fontVariations: [FontVariation('wght', wght)],
  height: height,
  color: color,
  decoration: TextDecoration.none,
);

/// Type scale. Reading face Lora (450, headings 650); interface face Atkinson
/// Hyperlegible Next (500). Nothing is lighter than 400.
class InkType {
  const InkType(this.p);
  final InkPalette p;

  TextStyle get title => _style(_book, 34, 650, 1.15, p.body);
  TextStyle get h1 => _style(_book, 28, 650, 1.2, p.body);
  TextStyle get h2 => _style(_book, 22, 650, 1.25, p.body);
  TextStyle get h3 => _style(_book, 20, 650, 1.3, p.body);
  TextStyle get body => _style(_book, 18, 450, 1.6, p.body);
  TextStyle get lead => _style(_book, 20, 450, 1.5, p.body);
  TextStyle get ui => _style(_ui, 17, 500, 1.3, p.body);
  TextStyle get uiStrong => _style(_ui, 17, 700, 1.3, p.body);
  TextStyle get caption => _style(_ui, 15, 500, 1.4, p.secondary);
  TextStyle get label => _style(_ui, 15, 700, 1.3, p.body);
  TextStyle get figure => _style(_book, 30, 650, 1.1, p.body);
}

/// The one accent: a subdued green that marks a goal as met.
extension InkSuccess on InkPalette {
  Color get success =>
      night ? const Color(0xFF8FD49C) : const Color(0xFF2E6B3A);
  Color get onSuccess =>
      night ? const Color(0xFF111111) : const Color(0xFFEEEEEE);
}

/// A faded red for destructive actions (kept muted, like the green).
extension InkDanger on InkPalette {
  Color get danger =>
      night ? const Color(0xFFE0A0A0) : const Color(0xFF9A4040);
  Color get onDanger =>
      night ? const Color(0xFF111111) : const Color(0xFFF4F4F4);
}
