import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../services/document_upload_service.dart';
import '../services/document_storage_service.dart';
import '../utils/document_icons.dart';
import '../app.dart'; // LockGate

class DocumentDetailScreen extends StatefulWidget {
  final DocumentType? documentType;
  final String memberId;
  final String? customName;

  const DocumentDetailScreen({
    super.key,
    this.documentType,
    required this.memberId,
    this.customName,
  });

  @override
  State<DocumentDetailScreen> createState() =>
      _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  bool loading = false;

  Future<void> _saveDocument(String path) async {
    final doc = DocumentModel(
      memberId: widget.memberId,
      documentType: widget.documentType,
      customName: widget.customName,
      filePath: path,
    );

    await DocumentStorageService.saveDocument(doc);

    if (!mounted) return;

    // ✅ RETURN DOCUMENT NAME TO PREVIOUS SCREEN
    Navigator.pop(
      context,
      widget.customName ??
          DocumentIcons.getTitle(widget.documentType!),
    );
  }

  /// 📁 UPLOAD FROM DEVICE
  Future<void> _uploadFromDevice() async {
    LockGate.suspendLock = true;

    final path = await DocumentUploadService.pickFromDevice();

    LockGate.suspendLock = false;

    if (path != null) {
      await _saveDocument(path);
    }
  }

  /// 📷 CAPTURE FROM CAMERA
  Future<void> _captureFromCamera() async {
    LockGate.suspendLock = true;

    final path = await DocumentUploadService.captureFromCamera();

    LockGate.suspendLock = false;

    if (path != null) {
      await _saveDocument(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.customName ?? DocumentIcons.getTitle(widget.documentType!);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.description,
                size: 80, color: Colors.blue),
            const SizedBox(height: 30),

            // 📁 UPLOAD FROM DEVICE
            SizedBox(
              width: 220,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text("Upload from Device"),
                onPressed: _uploadFromDevice,
              ),
            ),

            const SizedBox(height: 14),

            // 📷 SCAN USING CAMERA
            SizedBox(
              width: 220,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: const Text("Scan using Camera"),
                onPressed: _captureFromCamera,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
