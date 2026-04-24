import 'dart:io';

import 'package:dio/dio.dart';

import '../models/establishment_model.dart';

class EstablishmentService {
  EstablishmentService({Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: _baseUrl));

  final Dio _dio;

  static const String _baseUrl = 'https://parking.visiontic.com.co/api';

  Future<List<EstablishmentModel>> getEstablishments() async {
    try {
      final Response<dynamic> response = await _dio.get('/establecimientos');

      _ensureSuccessStatus(
        response,
        defaultMessage: 'Error al listar establecimientos',
      );

      final dynamic payload = _extractData(response.data);
      if (payload is! List) {
        throw Exception(
          'Error al listar establecimientos: formato de respuesta invalido.',
        );
      }

      return payload
          .map<EstablishmentModel>((dynamic item) {
            if (item is! Map) {
              throw Exception(
                'Error al listar establecimientos: un registro tiene formato invalido.',
              );
            }
            return EstablishmentModel.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false);
    } on DioException catch (e) {
      throw Exception(
        _buildDioErrorMessage(
          e,
          fallback: 'Error de red al listar establecimientos',
        ),
      );
    } catch (e) {
      throw Exception('Error inesperado al listar establecimientos: $e');
    }
  }

  Future<EstablishmentModel> getEstablishmentById(int id) async {
    try {
      final Response<dynamic> response = await _dio.get(
        '/establecimientos/$id',
      );

      _ensureSuccessStatus(
        response,
        defaultMessage: 'Error al consultar el establecimiento',
      );

      final dynamic payload = _extractData(response.data);
      if (payload is! Map) {
        throw Exception(
          'Error al consultar el establecimiento: formato de respuesta invalido.',
        );
      }

      return EstablishmentModel.fromJson(Map<String, dynamic>.from(payload));
    } on DioException catch (e) {
      throw Exception(
        _buildDioErrorMessage(
          e,
          fallback: 'Error de red al consultar el establecimiento',
        ),
      );
    } catch (e) {
      throw Exception('Error inesperado al consultar el establecimiento: $e');
    }
  }

  Future<void> createEstablishment({
    required String nombre,
    required String nit,
    required String direccion,
    required String telefono,
    required File? logo,
  }) async {
    try {
      final FormData formData = await _buildMultipartFormData(
        nombre: nombre,
        nit: nit,
        direccion: direccion,
        telefono: telefono,
        logo: logo,
      );

      final Response<dynamic> response = await _dio.post(
        '/establecimientos',
        data: formData,
      );

      _ensureSuccessStatus(
        response,
        defaultMessage: 'Error al crear el establecimiento',
      );
    } on DioException catch (e) {
      throw Exception(
        _buildDioErrorMessage(
          e,
          fallback: 'Error de red al crear el establecimiento',
        ),
      );
    } catch (e) {
      throw Exception('Error inesperado al crear el establecimiento: $e');
    }
  }

  Future<void> updateEstablishment({
    required int id,
    required String nombre,
    required String nit,
    required String direccion,
    required String telefono,
    required File? logo,
  }) async {
    try {
      final FormData formData = await _buildMultipartFormData(
        nombre: nombre,
        nit: nit,
        direccion: direccion,
        telefono: telefono,
        logo: logo,
        methodOverride: 'PUT',
      );

      final Response<dynamic> response = await _dio.post(
        '/establecimiento-update/$id',
        data: formData,
      );

      _ensureSuccessStatus(
        response,
        defaultMessage: 'Error al actualizar el establecimiento',
      );
    } on DioException catch (e) {
      throw Exception(
        _buildDioErrorMessage(
          e,
          fallback: 'Error de red al actualizar el establecimiento',
        ),
      );
    } catch (e) {
      throw Exception('Error inesperado al actualizar el establecimiento: $e');
    }
  }

  Future<void> deleteEstablishment(int id) async {
    try {
      final Response<dynamic> response = await _dio.delete(
        '/establecimientos/$id',
      );

      _ensureSuccessStatus(
        response,
        defaultMessage: 'Error al eliminar el establecimiento',
      );
    } on DioException catch (e) {
      throw Exception(
        _buildDioErrorMessage(
          e,
          fallback: 'Error de red al eliminar el establecimiento',
        ),
      );
    } catch (e) {
      throw Exception('Error inesperado al eliminar el establecimiento: $e');
    }
  }

  Future<FormData> _buildMultipartFormData({
    required String nombre,
    required String nit,
    required String direccion,
    required String telefono,
    required File? logo,
    String? methodOverride,
  }) async {
    final MultipartFile? logoFile = logo == null
        ? null
        : await MultipartFile.fromFile(
            logo.path,
            filename: logo.uri.pathSegments.isNotEmpty
                ? logo.uri.pathSegments.last
                : 'logo.jpg',
          );

    final Map<String, dynamic> map = <String, dynamic>{
      'nombre': nombre,
      'nit': nit,
      'direccion': direccion,
      'telefono': telefono,
      ...?methodOverride == null
          ? null
          : <String, dynamic>{'_method': methodOverride},
      ...?logoFile == null ? null : <String, dynamic>{'logo': logoFile},
    };

    return FormData.fromMap(map);
  }

  dynamic _extractData(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data')) {
      return responseData['data'];
    }
    return responseData;
  }

  void _ensureSuccessStatus(
    Response<dynamic> response, {
    required String defaultMessage,
  }) {
    final int? statusCode = response.statusCode;
    if (statusCode == null || statusCode < 200 || statusCode >= 300) {
      throw Exception('$defaultMessage: codigo HTTP ${response.statusCode}.');
    }

    final dynamic body = response.data;
    if (body is Map<String, dynamic> && body.containsKey('success')) {
      final dynamic success = body['success'];
      if (success is bool && !success) {
        final String message = (body['message'] ?? defaultMessage).toString();
        throw Exception(message);
      }
    }
  }

  String _buildDioErrorMessage(DioException e, {required String fallback}) {
    final int? statusCode = e.response?.statusCode;
    final dynamic body = e.response?.data;
    String details = e.message ?? 'Sin detalle.';

    if (body is Map<String, dynamic> && body['message'] != null) {
      details = body['message'].toString();
    }

    return '$fallback${statusCode != null ? ' (HTTP $statusCode)' : ''}: $details';
  }
}
