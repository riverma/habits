/// Tally marks and the 10-week heatmap, drawn in Ink grays.
library;

import 'package:flutter/widgets.dart';

import '../core/dates.dart';
import '../core/models.dart';
import '../strings.dart';
import 'theme.dart';
import 'tokens.dart';

/// Tally marks: groups of five (four strokes and a diagonal).
class TallyMarks extends StatelessWidget {
  const TallyMarks({super.key, required this.count, required this.color});
  final int count;
  final Color color;

  static const groupW = 28.0, groupH = 32.0, gap = 8.0;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox(height: groupH);
    final groups = (count / 5).ceil();
    final w = groups * groupW + (groups - 1) * gap;
    return SizedBox(
      height: groupH,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: ExcludeSemantics(
          child: CustomPaint(
            size: Size(w, groupH),
            painter: _TallyPainter(count, color),
          ),
        ),
      ),
    );
  }
}

class _TallyPainter extends CustomPainter {
  _TallyPainter(this.n, this.color);
  final int n;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const h = TallyMarks.groupH;
    final full = n ~/ 5, rem = n % 5;
    var x = 0.0;
    void verticals(int k) {
      for (var i = 0; i < k; i++) {
        final xx = x + 3 + i * 5;
        canvas.drawLine(Offset(xx, 3), Offset(xx, h - 3), paint);
      }
    }

    for (var g = 0; g < full; g++) {
      verticals(4);
      canvas.drawLine(Offset(x - 1, h - 4), Offset(x + 25, 4), paint);
      x += TallyMarks.groupW + TallyMarks.gap;
    }
    if (rem > 0) verticals(rem);
  }

  @override
  bool shouldRepaint(_TallyPainter o) => o.n != n || o.color != color;
}

/// Heatmap for one habit. Columns are weeks, rows are weekdays (Sun..Sat),
/// today in the right-most column on its weekday row.
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.data,
    required this.habit,
    required this.today,
    this.weeks = 10,
  });
  final HabitData data;
  final Habit habit;
  final String today;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        // Fill the full width; cells are as wide as needed, at most 24 tall.
        const gap = 3.0, rows = 7;
        final cw = (c.maxWidth - gap * (weeks - 1)) / weeks;
        final ch = cw.clamp(8.0, 24.0);
        final h = rows * (ch + gap) - gap;
        return Semantics(
          image: true,
          label: S.heatLabel(
            weeks,
            habit.name.isEmpty ? S.habitWord : habit.name,
          ),
          child: CustomPaint(
            size: Size(c.maxWidth, h),
            painter: _HeatPainter(data, habit, today, weeks, cw, ch, gap, p),
          ),
        );
      },
    );
  }
}

enum HeatCell { pass, fail, none, future }

class _HeatPainter extends CustomPainter {
  _HeatPainter(
    this.data,
    this.habit,
    this.today,
    this.weeks,
    this.cellW,
    this.cellH,
    this.gap,
    this.p,
  );
  final HabitData data;
  final Habit habit;
  final String today;
  final int weeks;
  final double cellW, cellH, gap;
  final InkPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    const rows = 7;
    final t = parseDateKey(today);
    final lastIndex = (weeks - 1) * rows + t.weekday % 7;
    final fill = Paint()..style = PaintingStyle.fill;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = p.rule;
    for (var c = 0; c < weeks; c++) {
      for (var r = 0; r < rows; r++) {
        final idx = c * rows + r;
        final d = DateTime(t.year, t.month, t.day - lastIndex + idx);
        final key = dateKey(d);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(c * (cellW + gap), r * (cellH + gap), cellW, cellH),
          const Radius.circular(2),
        );
        switch (cellState(data, habit, key, today)) {
          case HeatCell.future:
            break; // days that haven't happened are left blank
          case HeatCell.pass:
            canvas.drawRRect(rect, fill..color = p.success);
          case HeatCell.fail:
            canvas.drawRRect(rect, fill..color = p.mark);
          case HeatCell.none:
            canvas.drawRRect(rect.deflate(0.5), line);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_HeatPainter o) => true;
}

HeatCell cellState(HabitData data, Habit habit, String key, String today) {
  if (key.compareTo(today) > 0) return HeatCell.future;
  final rec = data.days[key];
  if (rec != null && rec.containsKey(habit.id)) {
    return (rec[habit.id] ?? 0) >= habit.minimum
        ? HeatCell.pass
        : HeatCell.fail;
  }
  return HeatCell.none;
}

/// The heatmap with its "last 10 weeks" caption and colour legend, used
/// under each habit on the checklist and on the Statistics page.
class HeatmapPanel extends StatelessWidget {
  const HeatmapPanel({
    super.key,
    required this.data,
    required this.habit,
    required this.today,
  });
  final HabitData data;
  final Habit habit;
  final String today;

  @override
  Widget build(BuildContext context) {
    final p = Ink.of(context);
    final t = InkType(p);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.last10Weeks, style: t.caption),
        const SizedBox(height: InkSpace.s2),
        Heatmap(data: data, habit: habit, today: today),
        const SizedBox(height: InkSpace.s3),
        Wrap(
          spacing: InkSpace.s4,
          runSpacing: InkSpace.s1,
          children: [
            _Key(p.success, null, S.legendMet),
            _Key(p.mark, null, S.legendMissed),
            _Key(null, p.rule, S.legendNone),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.fill, this.edge, this.label);
  final Color? fill, edge;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = InkType(Ink.of(context));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            border: edge == null ? null : Border.all(color: edge!),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: InkSpace.s2),
        Flexible(child: Text(label, style: t.caption)),
      ],
    );
  }
}
