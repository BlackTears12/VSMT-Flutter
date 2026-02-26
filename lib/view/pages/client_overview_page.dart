import 'package:flutter/material.dart';
import 'package:vsmt_app/view/pages/main_page_viewmodel.dart';
import 'package:vsmt_app/view/widgets/process_table.dart';
import 'package:vsmt_app/view/widgets/utilization_chart.dart';
import 'package:vsmt_app/view/widgets/utilization_chart_model.dart';
import 'package:vsmt_app/view/widgets/utilization_gauge.dart';
import 'package:collection/collection.dart';

class PerfWidgetContainer extends StatelessWidget {
  final Widget child;

  const PerfWidgetContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 1,
      heightFactor: 0.7,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(width: 2),
          borderRadius: BorderRadius.circular(100),
          color: Theme.of(context).cardColor,
        ),
        child: child,
      ),
    );
  }
}

class ClientOverviewPage extends StatelessWidget {
  final MainPageViewmodel viewmodel;

  const ClientOverviewPage({super.key, required this.viewmodel});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      spacing: 10,
      children: [
        Center(
          child: Text(
            viewmodel.getClientName(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            children: [
              Expanded(
                flex: 1,
                child: PerfWidgetContainer(
                  child: UtilizationChart(
                    model: UtilizationChartModel(dataExtractor: (rt) => 0.0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
