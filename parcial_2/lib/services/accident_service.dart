import 'package:dio/dio.dart';

import '../models/accident_model.dart';

class AccidentService {
  AccidentService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _endpoint =
      'https://www.datos.gov.co/resource/ezt8-5wyj.json';

  Future<List<AccidentModel>> getAccidents() async {
    try {
      final Response<dynamic> response = await _dio.get(
        _endpoint,
        queryParameters: <String, dynamic>{r'$limit': 100000},
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Error al obtener accidentes: codigo HTTP ${response.statusCode}.',
        );
      }

      final dynamic payload = response.data;
      if (payload is! List) {
        throw Exception(
          'Error al obtener accidentes: formato de respuesta invalido.',
        );
      }

      return payload
          .map<AccidentModel>((dynamic item) {
            if (item is! Map) {
              throw Exception(
                'Error al obtener accidentes: un registro tiene formato invalido.',
              );
            }
            return AccidentModel.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false);
    } on DioException catch (e) {
      final int? statusCode = e.response?.statusCode;
      final String message =
          e.response?.statusMessage ?? e.message ?? 'Sin detalle.';
      throw Exception(
        'Error de red al obtener accidentes'
        '${statusCode != null ? ' (HTTP $statusCode)' : ''}: $message',
      );
    } catch (e) {
      throw Exception('Error inesperado al obtener accidentes: $e');
    }
  }
}
