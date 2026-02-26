import 'package:event/event.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/context_model.dart';
import 'package:vsmt_app/model/runtime_metric_model.dart';
import 'package:vsmt_app/model/series_data_provider.dart';

class ProcessTableModel extends ValueNotifier {
  List<ProcessInfo> _data = List.empty();
  late ClientID _currentContext;

  List<ProcessInfo> get data => _data;

  ProcessTableModel() : super(null) {
    _currentContext = ContextModel().context;
    RuntimeMetricModel().subscribeForSeriesUpdate(
      _currentContext,
      _onSeriesUpdated,
    );
    ContextModel().subscribe(_onContextChanged);
    _data = RuntimeMetricModel().getMostRecent(_currentContext).processes;
  }

  void _onSeriesUpdated(SeriesUpdatedArgs<RuntimeMetric> arg) {
    _data = arg.value.processes;
    notifyListeners();
  }

  void _onContextChanged(EventArgs? e) async {
    RuntimeMetricModel().unsubscribeForSeriesUpdate(
      _currentContext,
      _onSeriesUpdated,
    );
    _currentContext = ContextModel().context;
    RuntimeMetricModel().subscribeForSeriesUpdate(
      _currentContext,
      _onSeriesUpdated,
    );
    _data = RuntimeMetricModel().getMostRecent(_currentContext).processes;
    notifyListeners();
  }
}

class ProcessTable extends StatelessWidget {
  final ProcessTableModel model = ProcessTableModel();
  ProcessTable({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => model,
      child: Consumer<ProcessTableModel>(
        builder: (context, value, child) => _buildTable(context),
      ),
    );
  }

  _buildTable(BuildContext context) {
    return SingleChildScrollView(
      child: DataTable(
        columns: [
          _buildColumn(context, "PID"),
          _buildColumn(context, "Executable"),
          _buildColumn(context, "CPU usage [%]"),
        ],
        rows: List.generate(
          model.data.length,
          (idx) => _buildRow(context, model.data[idx]),
        ),
      ),
    );
  }

  _buildColumn(BuildContext context, String label) => DataColumn(
    label: Text(label, style: Theme.of(context).textTheme.titleSmall),
  );

  _buildCell(BuildContext context, String value) =>
      DataCell(Text(value, style: Theme.of(context).textTheme.displaySmall));

  _buildRow(BuildContext context, ProcessInfo proc) {
    return DataRow(
      cells: [
        _buildCell(context, proc.pid.toString()),
        _buildCell(context, proc.executable.toString()),
        _buildCell(context, proc.processorUsage.toString()),
      ],
    );
  }
}
