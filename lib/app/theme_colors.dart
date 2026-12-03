import 'package:flutter/material.dart';
import 'epoch_app.dart';
import 'layout_constants.dart';

bool _isNight(BuildContext context) =>
    context.findAncestorStateOfType<EpochAppState>()?.isNightMode ?? false;

/// Pure part, testable without a widget tree.
Color mutedColorFor(ColorScheme scheme, {required bool isNight}) =>
    isNight ? scheme.outline : scheme.onSurface.withAlpha(kAlphaMuted);

Color disabledColorFor(ColorScheme scheme, {required bool isNight}) => isNight
    ? scheme.outlineVariant
    : scheme.onSurface.withAlpha(kAlphaDisabled);

Color mutedColor(BuildContext context) =>
    mutedColorFor(Theme.of(context).colorScheme, isNight: _isNight(context));

Color disabledColor(BuildContext context) =>
    disabledColorFor(Theme.of(context).colorScheme, isNight: _isNight(context));

/// Background of a tile on the page, and of a value field inside a tile.
Color tileFillColor(ColorScheme scheme) => Color.alphaBlend(
  scheme.onSurface.withAlpha(kAlphaTileFill),
  scheme.surface,
);

Color fieldFillColor(ColorScheme scheme) => Color.alphaBlend(
  scheme.onSurface.withAlpha(kAlphaFieldFill),
  tileFillColor(scheme),
);

Map<String, Color> surfacesOf(ColorScheme scheme) => {
  'page': scheme.surface,
  'tile': tileFillColor(scheme),
  'field': fieldFillColor(scheme),
};
