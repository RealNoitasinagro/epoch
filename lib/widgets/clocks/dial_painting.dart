import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Drawing helpers shared by the analog clock and the fuzzy clock. Angles are
/// radians, clockwise from 12 o'clock; distances are absolute (the callers
/// multiply fractions of the dial radius). The canvas origin is the center.
const double kFullCircle = 2 * math.pi;

/// Width of the dial's outer rim, as a fraction of the dial radius.
const double kDialRimWidth = 0.035;
const double kDialRimRadius = 1 - kDialRimWidth / 2;

/// Hands: the cutout is a share of the hand length, near the tip.
const double _cutoutStart = 0.58;
const double _cutoutEnd = 0.88;
const double _cutoutWidthFraction = 0.45;

Offset dialPointAt(double angle, double distance) =>
    Offset(distance * math.sin(angle), -distance * math.cos(angle));

Paint dialStrokePaint(Color color, double width, {int? alpha}) => Paint()
  ..color = alpha == null ? color : color.withAlpha(alpha)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..isAntiAlias = true;

void paintDialRim(Canvas canvas, double radius, Color color) =>
    canvas.drawCircle(
      Offset.zero,
      radius * kDialRimRadius,
      dialStrokePaint(color, radius * kDialRimWidth),
    );

void paintDialTick(
  Canvas canvas,
  double radius,
  double angle,
  double outerRadius,
  double length,
  Paint paint,
) {
  canvas.drawLine(
    dialPointAt(angle, radius * outerRadius),
    dialPointAt(angle, radius * (outerRadius - length)),
    paint,
  );
}

void paintDialText(Canvas canvas, String text, Offset center, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
}

/// Hand pointing up from the center, rounded at both ends.
RRect dialHandOutline(double length, double width) => RRect.fromLTRBR(
  -width / 2,
  -length,
  width / 2,
  width / 2,
  Radius.circular(width / 2),
);

RRect dialHandCutout(double length, double width) {
  final halfWidth = width * _cutoutWidthFraction / 2;
  return RRect.fromLTRBR(
    -halfWidth,
    -length * _cutoutEnd,
    halfWidth,
    -length * _cutoutStart,
    Radius.circular(halfWidth),
  );
}

/// Every hand gets its own layer: the holes (cutout, inside of the center
/// ring) are erased with BlendMode.clear, which works on every backend and
/// touches neither the other hands nor the dial.
void paintDialHand(
  Canvas canvas,
  double radius,
  Color color,
  double angle, {
  required RRect outline,
  RRect? cutout,
  required double centerHoleRadius,
}) {
  final clearPaint = Paint()..blendMode = BlendMode.clear;
  canvas.saveLayer(
    Rect.fromCircle(center: Offset.zero, radius: radius),
    Paint(),
  );
  canvas.rotate(angle);
  canvas.drawRRect(
    outline,
    Paint()
      ..color = color
      ..isAntiAlias = true,
  );
  if (cutout != null) canvas.drawRRect(cutout, clearPaint);
  canvas.drawCircle(Offset.zero, centerHoleRadius, clearPaint);
  canvas.restore();
}
