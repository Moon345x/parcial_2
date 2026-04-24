import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../isolates/accident_stats_isolate.dart';
import '../../models/accident_model.dart';
import '../../services/accident_service.dart';

enum _AccidentsStatus { loading, success, error }

class _BarDatum {
  const _BarDatum({required this.label, required this.value});

  final String label;
  final int value;
}

class AccidentsScreen extends StatefulWidget {
  const AccidentsScreen({super.key});

  @override
  State<AccidentsScreen> createState() => _AccidentsScreenState();
}

class _AccidentsScreenState extends State<AccidentsScreen> {
  static const List<String> _classOrder = <String>[
    'Choque',
    'Atropello',
    'Volcamiento',
    'Otros',
  ];

  static const List<String> _severityOrder = <String>[
    'Con muertos',
    'Con heridos',
    'Solo da\u00f1os',
  ];

  static const List<String> _weekdayOrder = <String>[
    'Lunes',
    'Martes',
    'Miercoles',
    'Jueves',
    'Viernes',
    'Sabado',
    'Domingo',
  ];

  final AccidentService _accidentService = AccidentService();

  _AccidentsStatus _status = _AccidentsStatus.loading;
  String _errorMessage = '';
  int _totalAccidents = 0;

  Map<String, int> _classDistribution = <String, int>{};
  Map<String, int> _severityDistribution = <String, int>{};
  Map<String, int> _weekdayDistribution = <String, int>{};
  List<_BarDatum> _topNeighborhoods = <_BarDatum>[];

  @override
  void initState() {
    super.initState();
    _loadAccidents();
  }

  Future<void> _loadAccidents() async {
    setState(() {
      _status = _AccidentsStatus.loading;
      _errorMessage = '';
    });

    try {
      final List<AccidentModel> accidents = await _accidentService
          .getAccidents();
      final Map<String, dynamic> stats = await AccidentStatsIsolate.process(
        accidents,
      );

      final Map<String, int> classDistribution = _orderedMap(
        stats['distribucionClaseAccidente'],
        _classOrder,
      );
      final Map<String, int> severityDistribution = _orderedMap(
        stats['distribucionGravedad'],
        _severityOrder,
      );
      final Map<String, int> weekdayDistribution = _orderedMap(
        stats['distribucionDiaSemana'],
        _weekdayOrder,
      );
      final List<_BarDatum> topNeighborhoods = _parseTopNeighborhoods(
        stats['top5Barrios'],
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _totalAccidents = accidents.length;
        _classDistribution = classDistribution;
        _severityDistribution = severityDistribution;
        _weekdayDistribution = weekdayDistribution;
        _topNeighborhoods = topNeighborhoods;
        _status = _AccidentsStatus.success;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _status = _AccidentsStatus.error;
        _errorMessage =
            'No pudimos cargar las estadisticas de accidentes. Intenta de nuevo.';
      });

      debugPrint('AccidentsScreen load error: $error');
    }
  }

  Map<String, int> _orderedMap(dynamic source, List<String> order) {
    final Map<String, int> values = <String, int>{
      for (final String key in order) key: 0,
    };

    if (source is Map) {
      for (final String key in order) {
        values[key] = _toInt(source[key]);
      }
    }

    return values;
  }

  List<_BarDatum> _parseTopNeighborhoods(dynamic source) {
    if (source is! List) {
      return const <_BarDatum>[];
    }

    return source
        .whereType<Map>()
        .map(
          (Map entry) => _BarDatum(
            label: (entry['barrio'] ?? 'Sin barrio').toString(),
            value: _toInt(entry['total']),
          ),
        )
        .toList(growable: false);
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        title: const Text('Analisis de Accidentes'),
        centerTitle: false,
      ),
      body: switch (_status) {
        _AccidentsStatus.loading => Skeletonizer(
          enabled: true,
          child: _AccidentsContent(
            totalAccidents: 0,
            classDistribution: const <String, int>{
              'Choque': 1,
              'Atropello': 1,
              'Volcamiento': 1,
              'Otros': 1,
            },
            severityDistribution: const <String, int>{
              'Con muertos': 1,
              'Con heridos': 1,
              'Solo da\u00f1os': 1,
            },
            topNeighborhoods: const <_BarDatum>[
              _BarDatum(label: 'Barrio A', value: 10),
              _BarDatum(label: 'Barrio B', value: 8),
              _BarDatum(label: 'Barrio C', value: 7),
              _BarDatum(label: 'Barrio D', value: 6),
              _BarDatum(label: 'Barrio E', value: 5),
            ],
            weekdayDistribution: const <String, int>{
              'Lunes': 1,
              'Martes': 1,
              'Miercoles': 1,
              'Jueves': 1,
              'Viernes': 1,
              'Sabado': 1,
              'Domingo': 1,
            },
          ),
        ),
        _AccidentsStatus.error => _ErrorState(
          message: _errorMessage,
          onRetry: _loadAccidents,
        ),
        _AccidentsStatus.success => _AccidentsContent(
          totalAccidents: _totalAccidents,
          classDistribution: _classDistribution,
          severityDistribution: _severityDistribution,
          topNeighborhoods: _topNeighborhoods,
          weekdayDistribution: _weekdayDistribution,
        ),
      },
    );
  }
}

class _AccidentsContent extends StatelessWidget {
  const _AccidentsContent({
    required this.totalAccidents,
    required this.classDistribution,
    required this.severityDistribution,
    required this.topNeighborhoods,
    required this.weekdayDistribution,
  });

  final int totalAccidents;
  final Map<String, int> classDistribution;
  final Map<String, int> severityDistribution;
  final List<_BarDatum> topNeighborhoods;
  final Map<String, int> weekdayDistribution;

  String _weekdayLabel(String source) {
    switch (source) {
      case 'Lunes':
        return 'Lun';
      case 'Martes':
        return 'Mar';
      case 'Miercoles':
        return 'Mie';
      case 'Jueves':
        return 'Jue';
      case 'Viernes':
        return 'Vie';
      case 'Sabado':
        return 'Sab';
      case 'Domingo':
        return 'Dom';
      default:
        return source;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double availableWidth = math.min(constraints.maxWidth, 1200);
        final bool twoColumns = availableWidth >= 960;
        final double cardWidth = twoColumns
            ? (availableWidth - 16) / 2
            : availableWidth;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SummaryCard(totalAccidents: totalAccidents),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: <Widget>[
                      SizedBox(
                        width: cardWidth,
                        child: _ChartCard(
                          title: 'Distribucion por tipo de accidente',
                          child: _PieChartWithLegend(
                            data: classDistribution,
                            colors: const <Color>[
                              Color(0xFF1D4ED8),
                              Color(0xFF0EA5E9),
                              Color(0xFFF97316),
                              Color(0xFF6B7280),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ChartCard(
                          title: 'Distribucion por severidad',
                          child: _PieChartWithLegend(
                            data: severityDistribution,
                            colors: const <Color>[
                              Color(0xFFDC2626),
                              Color(0xFFF59E0B),
                              Color(0xFF16A34A),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ChartCard(
                          title: 'Top 5 barrios con mas accidentes',
                          child: _BarChartSection(
                            items: topNeighborhoods,
                            barColor: const Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ChartCard(
                          title: 'Distribucion semanal de accidentes',
                          child: _BarChartSection(
                            items: weekdayDistribution.entries
                                .map(
                                  (MapEntry<String, int> entry) => _BarDatum(
                                    label: entry.key,
                                    value: entry.value,
                                  ),
                                )
                                .toList(growable: false),
                            barColor: const Color(0xFF7C3AED),
                            labelBuilder: _weekdayLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.totalAccidents});

  final int totalAccidents;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFDCEBFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.insights_rounded, color: Color(0xFF1D4ED8)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Resumen general',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total accidentes cargados: $totalAccidents',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(height: 300, child: child),
        ],
      ),
    );
  }
}

class _PieChartWithLegend extends StatelessWidget {
  const _PieChartWithLegend({required this.data, required this.colors});

  final Map<String, int> data;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final int total = data.values.fold<int>(
      0,
      (int sum, int value) => sum + value,
    );
    if (total == 0) {
      return const _EmptyChartState();
    }

    final List<MapEntry<String, int>> entries = data.entries.toList(
      growable: false,
    );

    return Row(
      children: <Widget>[
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 34,
              pieTouchData: PieTouchData(enabled: true),
              sections: List<PieChartSectionData>.generate(entries.length, (
                int index,
              ) {
                final MapEntry<String, int> entry = entries[index];
                final double percent = (entry.value / total) * 100;
                return PieChartSectionData(
                  value: entry.value.toDouble(),
                  color: colors[index % colors.length],
                  radius: 52,
                  title: '${percent.toStringAsFixed(0)}%',
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List<Widget>.generate(entries.length, (int index) {
              final MapEntry<String, int> entry = entries[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _BarChartSection extends StatelessWidget {
  const _BarChartSection({
    required this.items,
    required this.barColor,
    this.labelBuilder,
  });

  final List<_BarDatum> items;
  final Color barColor;
  final String Function(String source)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyChartState();
    }

    final double maxY =
        (items
                .map((_BarDatum item) => item.value)
                .fold<int>(0, math.max)
                .toDouble() *
            1.2) +
        1;

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: math.max(1, (maxY / 5).floor()).toDouble(),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem:
                (
                  BarChartGroupData group,
                  int groupIndex,
                  BarChartRodData rod,
                  int rodIndex,
                ) {
                  final String label = items[group.x].label;
                  return BarTooltipItem(
                    '$label\n${rod.toY.toInt()}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (double value, TitleMeta meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (double value, TitleMeta meta) {
                final int index = value.toInt();
                if (index < 0 || index >= items.length) {
                  return const SizedBox.shrink();
                }

                final String label = labelBuilder != null
                    ? labelBuilder!(items[index].label)
                    : _abbreviate(items[index].label);
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(items.length, (int index) {
          return BarChartGroupData(
            x: index,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: items[index].value.toDouble(),
                width: 18,
                color: barColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          );
        }),
      ),
    );
  }

  String _abbreviate(String source) {
    final String clean = source.trim();
    if (clean.length <= 10) {
      return clean;
    }
    return '${clean.substring(0, 9)}...';
  }
}

class _EmptyChartState extends StatelessWidget {
  const _EmptyChartState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Sin datos disponibles',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.wifi_off_rounded,
                size: 46,
                color: Color(0xFF475569),
              ),
              const SizedBox(height: 14),
              const Text(
                'Ups, ocurrio un problema',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(fontSize: 14, color: Color(0xFF475569)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
