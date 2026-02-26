import 'dart:ffi';

import 'package:event/event.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:vsmt_app/data/constants.dart';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/context_model.dart';
import 'package:vsmt_app/model/runtime_metric_model.dart';
import 'package:vsmt_app/model/series_data_provider.dart';

class UtilizationChartModel extends ValueNotifier {
  final double Function(RuntimeMetric) dataExtractor;
  List<double> _data = List.filled(Constants.seriesSize, 0.0);
  late ClientID _currentContext;

  List<double> get data => _data;

  UtilizationChartModel({required this.dataExtractor}) : super(null) {
    _currentContext = ContextModel().context;
    _onContextChanged(null);
    RuntimeMetricModel().subscribe(_onContextChanged);
    ContextModel().subscribe(_onContextChanged);
  }

  void _onSeriesUpdated(SeriesUpdatedArgs<RuntimeMetric> arg) {
    _data.removeAt(0);
    _data.add(dataExtractor(arg.value));
    notifyListeners();
  }

  void _onContextChanged(EventArgs? e) async {
    _data = await RuntimeMetricModel().getSeriesWith(
      ContextModel().context,
      dataExtractor,
    );

    RuntimeMetricModel().unsubscribeForSeriesUpdate(
      _currentContext,
      _onSeriesUpdated,
    );
    RuntimeMetricModel().subscribeForSeriesUpdate(
      ContextModel().context,
      _onSeriesUpdated,
    );
    _currentContext = ContextModel().context;
    notifyListeners();
  }
}
