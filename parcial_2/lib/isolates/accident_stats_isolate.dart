import 'dart:isolate';

import '../models/accident_model.dart';

class AccidentStatsIsolate {
  const AccidentStatsIsolate._();

  static Future<Map<String, dynamic>> process(
    List<AccidentModel> accidents,
  ) async {
    final List<Map<String, dynamic>> payload = accidents
        .map((AccidentModel accident) => accident.toJson())
        .toList(growable: false);

    return Isolate.run(() {
      final Stopwatch stopwatch = Stopwatch()..start();
      // ignore: avoid_print
      print('[Isolate] Iniciado — ${payload.length} registros recibidos');

      final Map<String, dynamic> result = _computeStats(payload);

      stopwatch.stop();
      // ignore: avoid_print
      print('[Isolate] Completado en ${stopwatch.elapsedMilliseconds} ms');
      return result;
    });
  }
}

Map<String, dynamic> _computeStats(List<Map<String, dynamic>> payload) {
  final Map<String, int> classDistribution = <String, int>{
    'Choque': 0,
    'Atropello': 0,
    'Volcamiento': 0,
    'Otros': 0,
  };

  final Map<String, int> severityDistribution = <String, int>{
    'Con muertos': 0,
    'Con heridos': 0,
    'Solo daños': 0,
  };

  final Map<String, int> dayDistribution = <String, int>{
    'Lunes': 0,
    'Martes': 0,
    'Miercoles': 0,
    'Jueves': 0,
    'Viernes': 0,
    'Sabado': 0,
    'Domingo': 0,
    'Desconocido': 0,
  };

  final Map<String, int> neighborhoodCounter = <String, int>{};

  for (final Map<String, dynamic> row in payload) {
    final String accidentClass = _classCategory(
      (row['clase_de_accidente'] ?? '').toString(),
    );
    classDistribution[accidentClass] =
        (classDistribution[accidentClass] ?? 0) + 1;

    final String severity = _severityCategory(
      (row['gravedad_del_accidente'] ?? '').toString(),
    );
    severityDistribution[severity] = (severityDistribution[severity] ?? 0) + 1;

    final String neighborhood = _cleanNeighborhood(
      (row['barrio_hecho'] ?? '').toString(),
    );
    neighborhoodCounter[neighborhood] =
        (neighborhoodCounter[neighborhood] ?? 0) + 1;

    final String day = _weekdayCategory((row['dia'] ?? '').toString());
    dayDistribution[day] = (dayDistribution[day] ?? 0) + 1;
  }

  final List<MapEntry<String, int>> sortedNeighborhoods =
      neighborhoodCounter.entries.toList()
        ..sort((MapEntry<String, int> a, MapEntry<String, int> b) {
          final int byCount = b.value.compareTo(a.value);
          if (byCount != 0) {
            return byCount;
          }
          return a.key.compareTo(b.key);
        });

  final List<Map<String, dynamic>> top5Neighborhoods = sortedNeighborhoods
      .take(5)
      .map(
        (MapEntry<String, int> entry) => <String, dynamic>{
          'barrio': entry.key,
          'total': entry.value,
        },
      )
      .toList(growable: false);

  return <String, dynamic>{
    'distribucionClaseAccidente': classDistribution,
    'distribucionGravedad': severityDistribution,
    'top5Barrios': top5Neighborhoods,
    'distribucionDiaSemana': dayDistribution,
  };
}

String _classCategory(String source) {
  final String value = _normalize(source);
  if (value.contains('choque')) {
    return 'Choque';
  }
  if (value.contains('atropell')) {
    return 'Atropello';
  }
  if (value.contains('volcam')) {
    return 'Volcamiento';
  }
  return 'Otros';
}

String _severityCategory(String source) {
  final String value = _normalize(source);
  if (value.contains('muert')) {
    return 'Con muertos';
  }
  if (value.contains('herid')) {
    return 'Con heridos';
  }
  return 'Solo daños';
}

String _weekdayCategory(String source) {
  final String value = _normalize(source);
  if (value.contains('lunes')) {
    return 'Lunes';
  }
  if (value.contains('martes')) {
    return 'Martes';
  }
  if (value.contains('miercoles')) {
    return 'Miercoles';
  }
  if (value.contains('jueves')) {
    return 'Jueves';
  }
  if (value.contains('viernes')) {
    return 'Viernes';
  }
  if (value.contains('sabado')) {
    return 'Sabado';
  }
  if (value.contains('domingo')) {
    return 'Domingo';
  }
  return 'Desconocido';
}

String _cleanNeighborhood(String source) {
  final String trimmed = source.trim();
  if (trimmed.isEmpty) {
    return 'Sin barrio';
  }
  return trimmed;
}

String _normalize(String source) {
  return source
      .toLowerCase()
      .trim()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');
}
