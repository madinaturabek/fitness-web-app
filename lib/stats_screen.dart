import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class StatsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Белсенділік статистикасы'),
        backgroundColor: const Color(0xFF0A0E27),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Апталық есеп',
              style: GoogleFonts.montserrat(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStatCard('🔥', 'Калория', '1,240', const Color(0xFFFF6B35)),
                const SizedBox(width: 16),
                _buildStatCard('⏱️', 'Сағат', '4.5', const Color(0xFF1AB7EA)),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              'Жағылған калория',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 250,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0E27),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 600,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          const style = TextStyle(color: Colors.grey, fontSize: 12);
                          Widget text;
                          switch (value.toInt()) {
                            case 0: text = const Text('Дс', style: style); break;
                            case 1: text = const Text('Сс', style: style); break;
                            case 2: text = const Text('Ср', style: style); break;
                            case 3: text = const Text('Бс', style: style); break;
                            case 4: text = const Text('Жм', style: style); break;
                            case 5: text = const Text('Сн', style: style); break;
                            case 6: text = const Text('Жс', style: style); break;
                            default: text = const Text('', style: style); break;
                          }
                          return SideTitleWidget(axisSide: meta.axisSide, child: text);
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _buildBarData(0, 300, const Color(0xFFFF6B35)),
                    _buildBarData(1, 450, const Color(0xFF1AB7EA)),
                    _buildBarData(2, 200, const Color(0xFFFF6B35)),
                    _buildBarData(3, 550, const Color(0xFF1AB7EA)),
                    _buildBarData(4, 350, const Color(0xFFFF6B35)),
                    _buildBarData(5, 500, const Color(0xFF1AB7EA)),
                    _buildBarData(6, 150, const Color(0xFFFF6B35)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF1AB7EA).withOpacity(0.2), const Color(0xFF0A0E27)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1AB7EA).withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars, color: Color(0xFF1AB7EA), size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Керемет жұмыс!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text('Сіз өткен аптаға қарағанда 15% көбірек калория жақтыңыз.', style: TextStyle(color: Colors.grey[400])),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String emoji, String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(title, style: TextStyle(color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarData(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 16,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
        ),
      ],
    );
  }
}
