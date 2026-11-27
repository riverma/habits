import 'package:flutter/widgets.dart';

import '../ink/icons.dart';
import '../ink/theme.dart';
import '../ink/tokens.dart';
import '../ink/widgets.dart';
import '../strings.dart';

/// Shared screen frame: header with a strong rule, centred reading column.
class InkPage extends StatelessWidget {
  const InkPage({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
    this.actions = const [],
    this.bottom,
    this.subHeader,
  });
  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? bottom;

  /// Pinned under the header rule (e.g. a section navigator).
  final Widget? subHeader;

  static const maxWidth = 640.0;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    // With very large text a pinned bottom bar could crowd out the content on
    // a small screen, so it scrolls with the page instead.
    final inline =
        bottom != null &&
        (MediaQuery.textScalerOf(context).scale(16) / 16 > 1.5 ||
            MediaQuery.sizeOf(context).height < 480);
    return ColoredBox(
      color: p.canvas,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    InkSpace.s4,
                    InkSpace.s3,
                    InkSpace.s4,
                    InkSpace.s3,
                  ),
                  child: Row(
                    children: [
                      if (onBack != null) ...[
                        InkIconButton(
                          glyph: InkGlyph.prev,
                          label: S.back,
                          onPressed: onBack,
                        ),
                        const SizedBox(width: InkSpace.s3),
                      ],
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(title, style: t.h1, maxLines: 1),
                          ),
                        ),
                      ),
                      for (final a in actions) ...[
                        const SizedBox(width: InkSpace.s2),
                        a,
                      ],
                    ],
                  ),
                ),
                const InkRule(strong: true),
                if (subHeader != null) ...[subHeader!, const InkRule()],
                Expanded(
                  // A plain scroll view (not a lazy list) so every child is
                  // built and a section can always be scrolled to.
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      InkSpace.s4,
                      InkSpace.s4,
                      InkSpace.s4,
                      InkSpace.s5,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...children,
                        if (inline) ...[
                          const SizedBox(height: InkSpace.s4),
                          bottom!,
                        ],
                      ],
                    ),
                  ),
                ),
                if (bottom != null && !inline) ...[
                  const InkRule(),
                  Padding(
                    padding: const EdgeInsets.all(InkSpace.s4),
                    child: bottom,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ink has no motion: screens change instantly.
Route<T> inkRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
  pageBuilder: (context, _, _) => builder(context),
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
);
