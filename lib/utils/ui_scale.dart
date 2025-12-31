import 'package:flutter/material.dart';

class UIScale {
  static const double designWidth = 411; // Android 14

  static double scale(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w / designWidth;
  }

  static double font(BuildContext context, double size) {
    return size * scale(context);
  }

  static double space(BuildContext context, double size) {
    return size * scale(context);
  }
}
