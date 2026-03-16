import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';
import 'package:hr_helper/app/provider/api_provider.dart';
import 'package:hr_helper/app/routes/app_routes.dart';
import 'package:hr_helper/app/services/storage_service.dart';
import 'package:pdfx/pdfx.dart';

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  PdfControllerPinch? _pdfController;
  bool _loading = true;
  String? _error;
  late final String _title;
  late final int _documentId;
  late final bool _isAdmin;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>?;
    _title = (args?['title'] ?? 'Document').toString();
    _documentId = args?['id'] as int? ?? 0;
    _isAdmin = Get.find<StorageService>().isAdmin;
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    if (_documentId == 0) {
      if (mounted) setState(() {
        _error = 'Invalid document';
        _loading = false;
      });
      return;
    }
    try {
      final api = Get.find<ApiProvider>();
      final bytes = await api.getDocumentPdfBytes(_documentId);
      if (!mounted) return;
      if (bytes.isEmpty) {
        setState(() {
          _error = 'Could not load document';
          _loading = false;
        });
        return;
      }
      final document = PdfDocument.openData(bytes);
      _pdfController = PdfControllerPinch(document: document);
      if (mounted) setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() {
        _error = 'Failed to load PDF: $e';
        _loading = false;
      });
    }
  }

  Future<void> _deleteDocument() async {
    final deleted = await Get.find<HomeController>().deleteDocumentWithConfirmation(
      _documentId,
      _title,
    );
    if (deleted && mounted) {
      Get.offAllNamed(AppRoutes.main_shell);
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Scaffold(
      appBar: AppBar(
        title: Text(
          _title,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        actions: [
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteDocument,
              tooltip: 'Delete document',
            ),
        ],
      ),
      body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 56, color: Colors.grey[500]),
              const SizedBox(height: 20),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey[700]),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  if (!mounted) return;
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _loadPdf();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return PdfViewPinch(
      controller: _pdfController!,
      builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
        documentLoaderBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        pageLoaderBuilder: (_) =>
            const Center(child: CircularProgressIndicator()),
        errorBuilder: (_, error) =>
            Center(child: Text('Error: $error')),
      ),
    );
  }
}
