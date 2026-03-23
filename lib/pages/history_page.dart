import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:fl_chart/fl_chart.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('bmi_history');
    final history = box.values.toList();

    List<FlSpot> spots = [];
    for (int i = 0; i < history.length; i++) {
      final item = history[i] as Map;
      spots.add(FlSpot(i.toDouble(), (item['bmi'] as double)));
    }

    return Scaffold(
      appBar: AppBar(title: Text("BMI History")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: history.isEmpty
            ? Center(child: Text("No data yet"))
            : LineChart(
          LineChartData(
            titlesData: FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: Colors.teal[100],
                barWidth: 3,
                dotData: FlDotData(show: true),
              )
            ],
          ),
        ),
      ),
    );
  }
}
