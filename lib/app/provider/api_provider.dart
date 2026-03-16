import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:path/path.dart' as p;

class ApiProvider extends GetxService {
  late Dio _dio;
  static const String _androidBaseUrl = 'http://192.168.100.10:8000';

  static String get baseUrl {
    if (Platform.isAndroid) {
      return _androidBaseUrl;
    }
    return 'http://127.0.0.1:8000';
  }

  Future<ApiProvider> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('🌐 $obj'),
      ),
    );

    return this;
  }

  // ==================== BASIC HTTP METHODS ====================

  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      return await _dio.get(path, queryParameters: queryParams);
    } on DioException catch (e) {
      throw _handleDioError(e, path);
    }
  }

  Future<Response> post(String path, {dynamic data, Options? options}) async {
    try {
      return await _dio.post(path, data: data, options: options);
    } on DioException catch (e) {
      throw _handleDioError(e, path);
    }
  }

  Future<Response> put(String path, {dynamic data, Options? options}) async {
    try {
      return await _dio.put(path, data: data, options: options);
    } on DioException catch (e) {
      throw _handleDioError(e, path);
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      throw _handleDioError(e, path);
    }
  }

  Exception _handleDioError(DioException e, String path) {
    final message = e.response?.data?.toString() ?? e.message ?? 'Request failed';
    return Exception('API $path: $message');
  }

  // ==================== SPECIFIC ENDPOINTS (Match Backend) ====================

  /// GET /health
  Future<Map<String, dynamic>> healthCheck() async {
    final response = await get('/health');
    return response.data as Map<String, dynamic>;
  }

  /// POST /ask
  Future<Map<String, dynamic>> askQuestion(String question) async {
    final response = await post('/ask', data: {'question': question});
    return response.data as Map<String, dynamic>;
  }

  /// POST /upload (admin-only: send Firebase ID token)
  Future<Map<String, dynamic>> uploadDocument(File pdfFile) async {
    final fileName = p.basename(pdfFile.path);

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(pdfFile.path, filename: fileName),
    });

    final headers = <String, dynamic>{};
    final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (idToken != null) {
      headers['Authorization'] = 'Bearer $idToken';
    }
    // Do not set Content-Type – Dio sets it (with boundary) for FormData

    final response = await _dio.post(
      '/upload',
      data: formData,
      options: Options(headers: headers.isNotEmpty ? headers : null),
    );

    return response.data as Map<String, dynamic>;
  }

  /// GET /documents
  Future<List<dynamic>> getDocuments() async {
    final response = await get('/documents');
    return response.data as List;
  }

  /// DELETE /document/{id}
  Future<Map<String, dynamic>> deleteDocument(int documentId) async {
    final response = await delete('/document/$documentId');
    return response.data as Map<String, dynamic>;
  }

  /// GET /documents/{id}/file - fetch PDF bytes for viewing.
  /// Try /documents/{id}/file (plural) since list uses /documents.
  Future<Uint8List> getDocumentPdfBytes(int documentId) async {
    final path = '/documents/$documentId/file';
    final response = await _dio.get<Uint8List>(
      path,
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data ?? Uint8List(0);
  }

  /// PUT /document/{id}
  Future<Map<String, dynamic>> updateDocument(int documentId, File newPdfFile) async {
    final fileName = p.basename(newPdfFile.path);

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(newPdfFile.path, filename: fileName),
    });

    final headers = <String, dynamic>{};
    final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (idToken != null) {
      headers['Authorization'] = 'Bearer $idToken';
    }
    // Do not set Content-Type – Dio sets it (with boundary) for FormData

    final response = await _dio.put(
      '/document/$documentId',
      data: formData,
      options: Options(headers: headers.isNotEmpty ? headers : null),
    );

    return response.data as Map<String, dynamic>;
  }
}
