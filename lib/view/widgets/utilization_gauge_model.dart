import 'package:flutter/material.dart';

class UtilizationGaugeModel extends ValueNotifier {
  double _value = 75;

  UtilizationGaugeModel() : super(null);

  double getValue() => _value;

  void update(double val) {
    _value = val;
    notifyListeners();
  }
}
