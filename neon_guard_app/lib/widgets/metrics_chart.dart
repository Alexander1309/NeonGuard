import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MetricsChart extends StatelessWidget {
  const MetricsChart({
    super.key,
    required this.bpmSeries,
    required this.spo2Series,
    required this.riesgoSeries,
    required this.movSeries,
    required this.tick,
    this.maxPoints = 120,
  });

  final List<FlSpot> bpmSeries;
  final List<FlSpot> spo2Series;
  final List<FlSpot> riesgoSeries;
  final List<FlSpot> movSeries;
  final int tick;
  final int maxPoints;

  @override
  Widget build(BuildContext context) {
    final minX = (tick - maxPoints).clamp(0, tick).toDouble();
    final maxX = tick.toDouble();

    return Container(
      height: 260,
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            offset: Offset(0, 2),
            color: Color(0x1A000000),
          ),
        ],
      ),
      child: Column(
        children: [
          // Leyenda
          Row(
            children: const [
              _LegendDot(color: Colors.redAccent),
              SizedBox(width: 6),
              Text('BPM'),
              SizedBox(width: 12),
              _LegendDot(color: Colors.blue),
              SizedBox(width: 6),
              Text('SpO₂'),
              SizedBox(width: 12),
              _LegendDot(color: Colors.orange),
              SizedBox(width: 6),
              Text('Riesgo'),
              SizedBox(width: 12),
              _LegendDot(color: Colors.deepPurple),
              SizedBox(width: 6),
              Text('Movimiento'),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 200,
                minX: minX,
                maxX: maxX,
                gridData: FlGridData(show: true),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    left: BorderSide(color: Colors.black12),
                    bottom: BorderSide(color: Colors.black12),
                    right: BorderSide(color: Colors.transparent),
                    top: BorderSide(color: Colors.transparent),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 20,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 18,
                      interval: 20,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List<FlSpot>.from(bpmSeries),
                    isCurved: true,
                    barWidth: 2,
                    color: Colors.redAccent,
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: List<FlSpot>.from(spo2Series),
                    isCurved: true,
                    barWidth: 2,
                    color: Colors.blue,
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: List<FlSpot>.from(riesgoSeries),
                    isCurved: true,
                    barWidth: 2,
                    color: Colors.orange,
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: List<FlSpot>.from(movSeries),
                    isCurved: true,
                    barWidth: 2,
                    color: Colors.deepPurple,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
