import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';
import 'package:hr_helper/app/controllers/main_shell_controller.dart';
import 'package:hr_helper/app/routes/app_routes.dart';
import 'package:hr_helper/app/services/storage_service.dart';
import 'package:shimmer/shimmer.dart';

class _DocumentListSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 28,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 120,
                      height: 12,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDocumentsState extends StatelessWidget {
  final bool isSearching;

  const _EmptyDocumentsState({required this.isSearching});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearching ? Icons.search_off : Icons.folder_open,
              size: 72,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 20),
            Text(
              isSearching ? 'No documents match your search' : 'No documents yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? 'Try a different search term'
                  : 'Upload a document to get started',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}

Widget documentsList() {
  final controller = Get.find<HomeController>();
  final storage = Get.find<StorageService>();

  return Obx(
    () {
      if (controller.isLoadingDocuments.value) {
        return _DocumentListSkeleton();
      }
      final filtered = controller.filteredDocuments;
      if (filtered.isEmpty) {
        return _EmptyDocumentsState(
          isSearching: controller.searchQuery.value.trim().isNotEmpty,
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final doc = filtered[index];
          return documentCard(
            controller: controller,
            doc: doc,
            isAdmin: storage.isAdmin,
          );
        },
      );
    },
  );
}

Widget documentCard({
  required HomeController controller,
  required Map<String, dynamic> doc,
  required bool isAdmin,
}) {
  final id = controller.documentId(doc);

  return Card(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: Colors.grey.shade200),
    ),
    margin: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      onTap: () {
        if (id != null) {
          Get.toNamed(
            AppRoutes.pdf_viewer,
            arguments: {
              'id': id,
              'title': controller.documentTitle(doc),
            },
          );
        } else if (Get.isRegistered<MainShellController>()) {
          Get.find<MainShellController>().switchToChat();
        } else {
          Get.toNamed(AppRoutes.chat);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.description_outlined, color: Colors.grey[600], size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.documentTitle(doc),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.documentUpdated(doc),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (controller.documentSizeAndPages(doc) != '—')
                        Text(
                          controller.documentSizeAndPages(doc),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                    ],
                  ),
                ),
                if (isAdmin && id != null)
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red[400], size: 22),
                    onPressed: () => controller.deleteDocumentWithConfirmation(
                      id,
                      controller.documentTitle(doc),
                    ),
                    tooltip: 'Delete document',
                  )
                else
                  Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
