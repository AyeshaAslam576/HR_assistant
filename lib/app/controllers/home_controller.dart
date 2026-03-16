import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/core/app_colors.dart';
import 'package:hr_helper/app/provider/api_provider.dart';

class HomeController extends GetxController {
  final ApiProvider api = Get.find<ApiProvider>();

  final RxList<Map<String, dynamic>> documents = <Map<String, dynamic>>[].obs;
  final RxInt qaCount = 0.obs;
  final RxDouble avgScore = 0.0.obs;

  final RxBool isLoadingDocuments = false.obs;
  final RxBool isAsking = false.obs;
  final RxBool isUploading = false.obs;

  final searchQuery = ''.obs;
  final askTextController = TextEditingController();
  final searchInputController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    askTextController.dispose();
    searchInputController.dispose();
    _searchDebounce?.cancel();
    super.onClose();
  }

  Timer? _searchDebounce;

  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      searchQuery.value = value;
      _searchDebounce = null;
    });
  }

  @override
  void onReady() {
    super.onReady();
    loadDocuments();
  }

  int get documentsCount => filteredDocuments.length;

  /// Documents filtered by search query (client-side if backend does not support search).
  List<Map<String, dynamic>> get filteredDocuments {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return documents.toList();
    return documents
        .where((d) => documentTitle(d).toLowerCase().contains(q))
        .toList();
  }

  /// Fetch documents from backend and update list + stats.
  Future<void> loadDocuments() async {
    isLoadingDocuments.value = true;
    try {
      final list = await api.getDocuments();
      documents.assignAll(
        List<Map<String, dynamic>>.from(list.map((e) => Map<String, dynamic>.from(e as Map)))
      );
    } catch (e) {
      Get.snackbar('Error', _backendErrorMessage(e, 'load documents'),
          backgroundColor: AppColors.error, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      documents.clear();
    } finally {
      isLoadingDocuments.value = false;
    }
  }

  /// Ask question via backend; can increment Q&A count if backend returns it.
  Future<void> askQuestion(String question) async {
    if (question.trim().isEmpty) return;
    isAsking.value = true;
    try {
      final result = await api.askQuestion(question.trim());
      qaCount.value = (qaCount.value + 1).clamp(0, 999999);
      final answer = result['answer'] ?? result['response'] ?? result['result'] ?? '';
      Get.snackbar('Answer', answer.isNotEmpty ? answer : 'No answer returned.',
          backgroundColor: AppColors.appBar, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', _backendErrorMessage(e, 'ask'),
          backgroundColor: AppColors.error, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isAsking.value = false;
    }
  }

  /// Pick a PDF and upload via backend.
  Future<void> uploadDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: false,
    );
    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);
    isUploading.value = true;
    try {
      await api.uploadDocument(file);
      Get.snackbar('Done', 'Document uploaded.',
          backgroundColor: AppColors.success, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      await loadDocuments();
    } catch (e) {
      Get.snackbar('Error', _backendErrorMessage(e, 'upload'),
          backgroundColor: AppColors.error, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isUploading.value = false;
    }
  }

  /// Delete document by id (backend expects int).
  Future<void> deleteDocument(int documentId, {String? title}) async {
    try {
      await api.deleteDocument(documentId);
      Get.snackbar('Done', 'Document deleted.',
          backgroundColor: AppColors.appBar, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      await loadDocuments();
    } catch (e) {
      Get.snackbar('Error', _backendErrorMessage(e, 'delete'),
          backgroundColor: AppColors.error, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Delete with confirmation dialog. Returns true if deleted.
  Future<bool> deleteDocumentWithConfirmation(int documentId, String title) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete document?'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    await deleteDocument(documentId, title: title);
    return true;
  }

  static String _backendErrorMessage(Object e, String action) {
    final msg = e.toString();
    if (msg.contains('connection timeout') || msg.contains('Connection timeout')) {
      return 'Backend unreachable. Is the server running at ${ApiProvider.baseUrl}?';
    }
    return '$action failed: $e';
  }

  /// Helper to get display values from a document map (backend shape may vary).
  String documentTitle(Map<String, dynamic> doc) {
    return (doc['name'] ?? doc['title'] ?? doc['filename'] ?? doc['file_name'] ?? 'Document').toString();
  }

  /// Format datetime as 12-hour (e.g. "Mar 14, 2026, 1:23 AM").
  String documentUpdated(Map<String, dynamic> doc) {
    final v = doc['updated_at'] ?? doc['created_at'] ?? doc['uploaded_at'] ?? '';
    final s = v.toString().trim();
    if (s.isEmpty) return '—';
    try {
      final dt = DateTime.tryParse(s);
      if (dt != null) {
        return DateFormat('MMM d, yyyy, h:mm a').format(dt);
      }
    } catch (_) {}
    return s;
  }

  /// Prefer pages; if only size (bytes), show human-readable KB/MB.
  String documentSizeAndPages(Map<String, dynamic> doc) {
    final pages = doc['pages'] ?? doc['page_count'] ?? '';
    if (pages.toString().isNotEmpty) {
      final n = int.tryParse(pages.toString()) ?? 0;
      return n > 0 ? '$n ${n == 1 ? 'page' : 'pages'}' : '—';
    }
    final size = doc['size'] ?? doc['file_size'] ?? '';
    if (size.toString().isEmpty) return '—';
    final bytes = int.tryParse(size.toString()) ?? 0;
    if (bytes <= 0) return '—';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  int? documentId(Map<String, dynamic> doc) {
    final id = doc['id'];
    if (id == null) return null;
    if (id is int) return id;
    if (id is num) return id.toInt();
    return int.tryParse(id.toString());
  }
}
