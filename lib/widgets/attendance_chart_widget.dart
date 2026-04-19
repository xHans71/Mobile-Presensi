// lib/widgets/attendance_chart_widget.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/attendance_chart_provider.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BAR CHART — Kehadiran Per Bulan (Tahunan)
// ─────────────────────────────────────────────────────────────────────────────

class AttendanceBarChart extends StatelessWidget {
  final List<MonthlyChartData> data;
  final int year;
  final bool isDark;

  const AttendanceBarChart({
    super.key,
    required this.data,
    required this.year,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final maxY = _maxValue();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Legend
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _LegendItem(color: primary, label: 'Hadir'),
            _LegendItem(color: AppTheme.warning, label: 'Terlambat'),
            _LegendItem(color: AppTheme.danger.withOpacity(0.7), label: 'Sakit/Izin'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY + 2,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) =>
                      isDark ? AppTheme.darkCard : Colors.white,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final m = data[groupIndex];
                    final labels = ['Hadir', 'Terlambat', 'Sakit/Izin'];
                    final values = [m.hadir, m.terlambat, m.sakitIzin];
                    return BarTooltipItem(
                      '${m.label}\n${labels[rodIndex]}: ${values[rodIndex]}',
                      GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.darkText : AppTheme.lightText,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          data[idx].label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.lightTextSecondary,
                          ),
                        ),
                      );
                    },
                    reservedSize: 24,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: maxY > 10 ? (maxY / 4).ceilToDouble() : 2,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                    reservedSize: 28,
                  ),
                ),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: isDark
                      ? AppTheme.darkBorder
                      : AppTheme.lightBorder,
                  strokeWidth: 0.8,
                ),
              ),
              barGroups: List.generate(data.length, (i) {
                final m = data[i];
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: m.hadir.toDouble(),
                      color: primary,
                      width: 6,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3)),
                    ),
                    BarChartRodData(
                      toY: m.terlambat.toDouble(),
                      color: AppTheme.warning,
                      width: 6,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3)),
                    ),
                    BarChartRodData(
                      toY: m.sakitIzin.toDouble(),
                      color: AppTheme.danger.withOpacity(0.7),
                      width: 6,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3)),
                    ),
                  ],
                  barsSpace: 2,
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  double _maxValue() {
    double max = 1;
    for (final m in data) {
      if (m.hadir > max) max = m.hadir.toDouble();
      if (m.terlambat > max) max = m.terlambat.toDouble();
      if (m.sakitIzin > max) max = m.sakitIzin.toDouble();
    }
    return max;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PIE CHART — Distribusi Status Periode
// ─────────────────────────────────────────────────────────────────────────────

class AttendancePieChart extends StatefulWidget {
  final PeriodChartData data;
  final bool isDark;
  final String periodeLabel;

  const AttendancePieChart({
    super.key,
    required this.data,
    required this.isDark,
    required this.periodeLabel,
  });

  @override
  State<AttendancePieChart> createState() => _AttendancePieChartState();
}

class _AttendancePieChartState extends State<AttendancePieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final sections = _buildSections();
    final total    = widget.data.total;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Pie
        SizedBox(
          width: 140,
          height: 140,
          child: total == 0
              ? Center(
                  child: Text(
                    'Tidak ada data',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: widget.isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.lightTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            _touchedIndex = -1;
                            return;
                          }
                          _touchedIndex =
                              response.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    sections: sections,
                    centerSpaceRadius: 36,
                    sectionsSpace: 2,
                  ),
                ),
        ),

        const SizedBox(width: 20),

        // Legend + values
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PieLegendItem(
                color: _pieColors[0],
                label: 'Hadir',
                value: widget.data.hadir,
                total: total,
                isDark: widget.isDark,
              ),
              _PieLegendItem(
                color: _pieColors[1],
                label: 'Terlambat',
                value: widget.data.terlambat,
                total: total,
                isDark: widget.isDark,
              ),
              _PieLegendItem(
                color: _pieColors[2],
                label: 'Sakit/Izin',
                value: widget.data.sakitIzin,
                total: total,
                isDark: widget.isDark,
              ),
              if (widget.data.cuti > 0)
                _PieLegendItem(
                  color: _pieColors[3],
                  label: 'Cuti',
                  value: widget.data.cuti,
                  total: total,
                  isDark: widget.isDark,
                ),
              if (widget.data.dinas > 0)
                _PieLegendItem(
                  color: _pieColors[4],
                  label: 'Dinas',
                  value: widget.data.dinas,
                  total: total,
                  isDark: widget.isDark,
                ),
              if (widget.data.mangkir > 0)
                _PieLegendItem(
                  color: _pieColors[5],
                  label: 'Mangkir',
                  value: widget.data.mangkir,
                  total: total,
                  isDark: widget.isDark,
                ),
              const SizedBox(height: 8),
              Text(
                'Total: $total hari',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: widget.isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const List<Color> _pieColors = [
    AppTheme.success,
    AppTheme.warning,
    Color(0xFFEF4444),
    Color(0xFF06B6D4),
    Color(0xFF8B5CF6),
    Color(0xFF64748B),
  ];

  List<PieChartSectionData> _buildSections() {
    final entries = [
      ('Hadir',      widget.data.hadir,      _pieColors[0]),
      ('Terlambat',  widget.data.terlambat,  _pieColors[1]),
      ('Sakit/Izin', widget.data.sakitIzin,  _pieColors[2]),
      ('Cuti',       widget.data.cuti,       _pieColors[3]),
      ('Dinas',      widget.data.dinas,      _pieColors[4]),
      ('Mangkir',    widget.data.mangkir,    _pieColors[5]),
    ].where((e) => e.$2 > 0).toList();

    return List.generate(entries.length, (i) {
      final isTouched = i == _touchedIndex;
      final e         = entries[i];
      final pct = widget.data.total > 0
          ? (e.$2 / widget.data.total * 100).toStringAsFixed(1)
          : '0';

      return PieChartSectionData(
        color: e.$3,
        value: e.$2.toDouble(),
        title: isTouched ? '$pct%' : '',
        radius: isTouched ? 46 : 38,
        titleStyle: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 11),
        ),
      ],
    );
  }
}

class _PieLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int value;
  final int total;
  final bool isDark;

  const _PieLegendItem({
    required this.color,
    required this.label,
    required this.value,
    required this.total,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0
        ? (value / total * 100).toStringAsFixed(0)
        : '0';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
            ),
          ),
          Text(
            '$value',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '($pct%)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}