import 'dart:ffi';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vsmt_app/view/widgets/utilization_chart_model.dart';

class UtilizationChart extends StatelessWidget {
  final UtilizationChartModel model;
  final Text label;
  final Color lineColor;

  const UtilizationChart({
    super.key,
    required this.model,
    this.label = const Text(""),
    this.lineColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        label,
        Expanded(
          flex: 1,
          child: ChangeNotifierProvider(
            create: (context) => model,
            child: Consumer<UtilizationChartModel>(
              builder: (context, value, child) => _buildChart(context),
            ),
          ),
        ),
      ],
    );
  }

  _buildChart(BuildContext context) {
    return LineChart(
      LineChartData(minY: 0, maxY: 100, lineBarsData: [_dataLine(model.data)]),
    );
  }

  LineChartBarData _dataLine(List<double> points) {
    return LineChartBarData(
      spots: List<FlSpot>.generate(
        points.length,
        (idx) => FlSpot(idx.roundToDouble(), points[idx]),
      ),
      dotData: const FlDotData(show: false),
      barWidth: 4,
      isCurved: false,
    );
  }
}
