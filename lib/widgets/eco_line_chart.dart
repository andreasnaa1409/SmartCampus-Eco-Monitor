import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EcoLineChart extends StatelessWidget {
  final List<double> values;
  final List<String> xLabels;
  final int highlightIndex;
  final String? tooltipTitle;
  final String? tooltipSubtitle;
  final double? thresholdValue;
  final String? thresholdLabel;
  final bool showAllPoints;
  final bool showYAxis;
  final String yUnit;
  final double height;
  final Color lineColor;

  const EcoLineChart({
    super.key,
    required this.values,
    required this.xLabels,
    this.highlightIndex = -1,
    this.tooltipTitle,
    this.tooltipSubtitle,
    this.thresholdValue,
    this.thresholdLabel,
    this.showAllPoints = false,
    this.showYAxis = false,
    this.yUnit = '°C',
    this.height = 170,
    this.lineColor = AppColors.tealPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = context.textMuted;
    final dark = context.isDark;

    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _EcoLineChartPainter(
              values: values,
              highlightIndex: highlightIndex,
              tooltipTitle: tooltipTitle,
              tooltipSubtitle: tooltipSubtitle,
              thresholdValue: thresholdValue,
              thresholdLabel: thresholdLabel,
              showAllPoints: showAllPoints,
              showYAxis: showYAxis,
              yUnit: yUnit,
              lineColor: lineColor,
              gridColor: dark ? AppColors.borderDark : const Color(0xFFE5EDF5),
              labelColor: textColor,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.only(left: showYAxis ? 34 : 4, right: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(xLabels.length, (i) {
              final isBold = highlightIndex >= 0 &&
                  (xLabels.length == values.length
                      ? i == highlightIndex
                      : i == (xLabels.length ~/ 2));
              return Text(
                xLabels[i],
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                  color: isBold ? context.textPrimary : context.textMuted,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _EcoLineChartPainter extends CustomPainter {
  final List<double> values;
  final int highlightIndex;
  final String? tooltipTitle;
  final String? tooltipSubtitle;
  final double? thresholdValue;
  final String? thresholdLabel;
  final bool showAllPoints;
  final bool showYAxis;
  final String yUnit;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;

  _EcoLineChartPainter({
    required this.values,
    required this.highlightIndex,
    required this.tooltipTitle,
    required this.tooltipSubtitle,
    required this.thresholdValue,
    required this.thresholdLabel,
    required this.showAllPoints,
    required this.showYAxis,
    required this.yUnit,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final leftPad = showYAxis ? 36.0 : 8.0;
    const rightPad = 12.0;
    const topPad = 34.0;
    const bottomPad = 10.0;

    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    double minVal = values.reduce(math.min);
    double maxVal = values.reduce(math.max);
    if (thresholdValue != null) {
      minVal = math.min(minVal, thresholdValue!);
      maxVal = math.max(maxVal, thresholdValue!);
    }
    final paddingRange = math.max((maxVal - minVal) * 0.2, 1.0);
    final plotMin = (minVal - paddingRange).floorToDouble();
    final plotMax = (maxVal + paddingRange * 0.6).ceilToDouble();
    final span = math.max(plotMax - plotMin, 1.0);

    double yFor(double v) => topPad + chartH - ((v - plotMin) / span) * chartH;
    double xFor(int i) => leftPad + (i / (values.length - 1)) * chartW;

    // Horizontal dashed grid lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    const gridCount = 3;
    for (int i = 0; i <= gridCount; i++) {
      final t = i / gridCount;
      final y = topPad + chartH * t;
      _drawDashedLine(
        canvas,
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      if (showYAxis) {
        final v = plotMax - (span * t);
        final tp = TextPainter(
          text: TextSpan(
            text: '${v.round()}$yUnit',
            style: TextStyle(fontSize: 9.5, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(0, y - tp.height / 2));
      }
    }

    // Optional threshold dashed line
    if (thresholdValue != null) {
      final ty = yFor(thresholdValue!);
      final threshPaint = Paint()
        ..color = AppColors.textMutedLight.withValues(alpha: 0.45)
        ..strokeWidth = 1.2;
      _drawDashedLine(
        canvas,
        Offset(leftPad, ty),
        Offset(size.width - rightPad, ty),
        threshPaint,
      );
      if (thresholdLabel != null) {
        final tp = TextPainter(
          text: TextSpan(
            text: thresholdLabel,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(size.width - rightPad - tp.width, ty - tp.height - 3),
        );
      }
    }

    // Build smooth cubic bezier path
    final points = List.generate(
      values.length,
      (i) => Offset(xFor(i), yFor(values[i])),
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final ctrlX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(ctrlX, p0.dy, ctrlX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, topPad + chartH)
      ..lineTo(points.first.dx, topPad + chartH)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.cyanAccent.withValues(alpha: 0.34),
          AppColors.cyanAccent.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, strokePaint);

    // Draw all nodes if requested
    if (showAllPoints) {
      for (int i = 0; i < points.length; i++) {
        canvas.drawCircle(points[i], 4.2, Paint()..color = Colors.white);
        canvas.drawCircle(
          points[i],
          4.2,
          Paint()
            ..color = lineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      }
    }

    // Draw highlight node + vertical line + tooltip pill
    if (highlightIndex >= 0 && highlightIndex < points.length) {
      final hp = points[highlightIndex];

      // Vertical guide line
      canvas.drawLine(
        Offset(hp.dx, hp.dy + 6),
        Offset(hp.dx, topPad + chartH),
        Paint()
          ..color = AppColors.textMutedLight.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
      );

      // Node dot
      canvas.drawCircle(hp, 6.2, Paint()..color = lineColor);
      canvas.drawCircle(hp, 3.2, Paint()..color = Colors.white);

      if (tooltipTitle != null) {
        final titlePainter = TextPainter(
          text: TextSpan(
            text: tooltipTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        TextPainter? subPainter;
        if (tooltipSubtitle != null) {
          subPainter = TextPainter(
            text: TextSpan(
              text: tooltipSubtitle,
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
        }

        final boxW = math.max(
              titlePainter.width,
              subPainter?.width ?? 0,
            ) +
            18;
        final boxH =
            titlePainter.height + (subPainter != null ? subPainter.height + 2 : 0) + 10;

        double bx = hp.dx - boxW / 2;
        bx = bx.clamp(leftPad, size.width - rightPad - boxW);
        final by = math.max(2.0, hp.dy - boxH - 12);

        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, boxW, boxH),
          const Radius.circular(10),
        );
        canvas.drawRRect(rrect, Paint()..color = AppColors.navyDark);

        titlePainter.paint(
          canvas,
          Offset(bx + (boxW - titlePainter.width) / 2, by + 5),
        );
        if (subPainter != null) {
          subPainter.paint(
            canvas,
            Offset(
              bx + (boxW - subPainter.width) / 2,
              by + 5 + titlePainter.height + 1,
            ),
          );
        }
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double x = p1.dx;
    while (x < p2.dx) {
      final nextX = math.min(x + dashWidth, p2.dx);
      canvas.drawLine(Offset(x, p1.dy), Offset(nextX, p2.dy), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _EcoLineChartPainter oldDelegate) => true;
}
