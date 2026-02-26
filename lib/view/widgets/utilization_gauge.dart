import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:vsmt_app/view/widgets/utilization_gauge_model.dart';

class UtilizationGauge extends StatelessWidget {
  final UtilizationGaugeModel model;
  final Color fillColor;
  final String title;

  const UtilizationGauge({
    super.key,
    required this.model,
    this.title = "",
    this.fillColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => model,
      child: Consumer<UtilizationGaugeModel>(
        builder: (context, value, child) => _buildGauge(context),
      ),
    );
  }

  _buildGauge(BuildContext context) {
    return SfRadialGauge(
      title: GaugeTitle(
        text: "CPU load",
        textStyle: Theme.of(context).textTheme.displayMedium,
      ),
      axes: <RadialAxis>[
        RadialAxis(
          minimum: 0,
          maximum: 100,
          radiusFactor: 1,
          labelFormat: "",
          showTicks: false,
          canScaleToFit: true,
          axisLineStyle: AxisLineStyle(thickness: 15),
          pointers: [
            RangePointer(
              value: model.getValue(),
              width: 15,
              sizeUnit: GaugeSizeUnit.logicalPixel,
              cornerStyle: CornerStyle.endCurve,
              color: fillColor,
            ),
          ],
          annotations: <GaugeAnnotation>[
            GaugeAnnotation(
              widget: Text(
                '${model.getValue().floor()}%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              angle: 90,
              positionFactor: 0.5,
            ),
          ],
        ),
      ],
    );
  }
}
