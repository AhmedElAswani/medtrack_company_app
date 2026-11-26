import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class PerformanceLineChart extends StatelessWidget {
  const PerformanceLineChart({super.key, required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Performance trend line chart',
      child: SizedBox(
        height: 92,
        width: double.infinity,
        child: CustomPaint(painter: _PerformanceChartPainter(values)),
      ),
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  const _PerformanceChartPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }

    final chartRect = Rect.fromLTWH(0, 4, size.width, size.height - 12);
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var index = 1; index < 4; index++) {
      final y = chartRect.top + chartRect.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final minimum = values.reduce(math.min);
    final maximum = values.reduce(math.max);
    final spread = maximum - minimum;
    final points = <Offset>[
      for (var index = 0; index < values.length; index++)
        Offset(
          chartRect.width * index / (values.length - 1),
          chartRect.bottom -
              (spread == 0 ? 0.5 : (values[index] - minimum) / spread) *
                  chartRect.height,
        ),
    ];
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, chartRect.bottom)
      ..lineTo(points.first.dx, chartRect.bottom)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x4434B99A), Color(0x0034B99A)],
        ).createShader(chartRect),
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.green
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PerformanceChartPainter oldDelegate) => true;
}

class TaskStatusDonut extends StatelessWidget {
  const TaskStatusDonut({
    super.key,
    required this.total,
    required this.completed,
    required this.pending,
    required this.overdue,
    this.size = 112,
  });

  final int total;
  final int completed;
  final int pending;
  final int overdue;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Task status chart, $total total tasks',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _TaskStatusPainter(
                completed: completed,
                pending: pending,
                overdue: overdue,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$total',
                  style:
                      (size < 72
                              ? Theme.of(context).textTheme.titleSmall
                              : Theme.of(context).textTheme.titleLarge)
                          ?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                ),
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.secondaryText,
                    fontSize: size < 72 ? 8 : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskStatusPainter extends CustomPainter {
  const _TaskStatusPainter({
    required this.completed,
    required this.pending,
    required this.overdue,
  });

  final int completed;
  final int pending;
  final int overdue;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [completed, pending, overdue];
    final colors = [AppColors.green, AppColors.blue, AppColors.orange];
    final total = values.fold<int>(0, (sum, value) => sum + value);
    if (total == 0) {
      return;
    }

    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.butt;
    var startAngle = -math.pi / 2;
    for (var index = 0; index < values.length; index++) {
      final sweep = values[index] / total * math.pi * 2;
      paint.color = colors[index];
      canvas.drawArc(rect.deflate(8), startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _TaskStatusPainter oldDelegate) => true;
}
