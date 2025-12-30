import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../services/document_storage_service.dart';
import '../widgets/document_card.dart';
import '../widgets/custom_document_card.dart';
import '../utils/document_icons.dart';
import 'document_detail_screen.dart';
import 'document_view_screen.dart';

class MemberDocumentsScreen extends StatefulWidget {
  final String memberId;
  final String memberName;

  const MemberDocumentsScreen({
    super.key,
    required this.memberId,
    required this.memberName,
  });

  @override
  State<MemberDocumentsScreen> createState() =>
      _MemberDocumentsScreenState();
}

class _MemberDocumentsScreenState extends State<MemberDocumentsScreen> {
  List<DocumentModel> customDocs = [];
  bool loading = true;

  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  // ✅ FIXED ORDER
  final List<DocumentType> fixedDocuments = [
    DocumentType.aadhaar,
    DocumentType.pan,
    DocumentType.rationCard,
    DocumentType.voterId,
    DocumentType.bankPassbook,
    DocumentType.drivingLicense,
    DocumentType.incomeCertificate,
    DocumentType.casteCertificate,
    DocumentType.ssc,
    DocumentType.intermediateOrDiploma,
    DocumentType.birthCertificate,
    DocumentType.passport,
    DocumentType.rc,
  ];

  @override
  void initState() {
    super.initState();
    _loadCustomDocs();
  }

  Future<void> _loadCustomDocs() async {
    final docs =
    await DocumentStorageService.getCustomDocuments(widget.memberId);

    if (!mounted) return;

    setState(() {
      customDocs = docs;
      loading = false;
    });
  }

  void _showUploadSuccess(String docName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$docName uploaded successfully"),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final primaryColor = Theme.of(context).colorScheme.primary;
    final textColor = Theme.of(context).colorScheme.onSurface;

    final filteredFixedDocs = fixedDocuments.where((docType) {
      return DocumentIcons.getTitle(docType)
          .toLowerCase()
          .contains(searchQuery);
    }).toList();

    final filteredCustomDocs = customDocs.where((doc) {
      return doc.customName!
          .toLowerCase()
          .contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("${widget.memberName}'s Documents"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // 🔍 SEARCH
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search documents",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (v) =>
                  setState(() => searchQuery = v.toLowerCase()),
            ),

            const SizedBox(height: 12),

            // 📄 GRID
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  // 🔹 FIXED DOCUMENTS
                  ...filteredFixedDocs.map(
                        (docType) => DocumentCard(
                      documentType: docType,
                      onTap: () async {
                        final doc =
                        await DocumentStorageService.getFixedDocument(
                          widget.memberId,
                          docType,
                        );

                        if (!mounted) return;

                        if (doc != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DocumentViewScreen(
                                documentName:
                                DocumentIcons.getTitle(docType),
                                filePath: doc.filePath,
                                memberId: widget.memberId,
                                documentType: docType,
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DocumentDetailScreen(
                                documentType: docType,
                                memberId: widget.memberId,
                              ),
                            ),
                          ).then((result) {
                            _loadCustomDocs();
                            if (result != null && mounted) {
                              _showUploadSuccess(result);
                            }
                          });
                        }
                      },
                    ),
                  ),

                  // 🔹 CUSTOM DOCUMENTS
                  ...filteredCustomDocs.map(
                        (doc) => CustomDocumentCard(
                      title: doc.customName!,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DocumentViewScreen(
                              documentName: doc.customName!,
                              filePath: doc.filePath,
                              memberId: widget.memberId,
                              documentType: null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // ➕ ADD MORE (ONLY WHEN NOT SEARCHING)
                  if (searchQuery.isEmpty)
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _showAddDialog(context),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: primaryColor),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add,
                                size: 46, color: primaryColor),
                            const SizedBox(height: 10),
                            Text(
                              "Add More Documents",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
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

  // ➕ ADD CUSTOM DOCUMENT
  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add New Document"),
        content: TextField(
          controller: controller,
          decoration:
          const InputDecoration(hintText: "Document name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DocumentDetailScreen(
                    documentType: null,
                    memberId: widget.memberId,
                    customName: name,
                  ),
                ),
              ).then((result) {
                _loadCustomDocs();
                if (result != null && mounted) {
                  _showUploadSuccess(result);
                }
              });
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
