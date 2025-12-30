import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/document_model.dart';
import '../services/document_upload_service.dart';
import '../services/document_storage_service.dart';
import '../app.dart'; // LockGate

class DocumentViewScreen extends StatefulWidget {
  final String documentName;
  final String filePath;
  final String memberId;
  final DocumentType? documentType;

  /// Optional preloaded image bytes (fast open)
  final Uint8List? imageBytes;

  const DocumentViewScreen({
    super.key,
    required this.documentName,
    required this.filePath,
    required this.memberId,
    this.documentType,
    this.imageBytes,
  });

  @override
  State<DocumentViewScreen> createState() => _DocumentViewScreenState();
}

class _DocumentViewScreenState extends State<DocumentViewScreen> {
  Uint8List? _bytes;
  bool loading = true;
  late bool isPdf;

  @override
  void initState() {
    super.initState();

    isPdf = widget.filePath.toLowerCase().endsWith('.pdf');

    // ⚡ Fast image load
    if (!isPdf) {
      if (widget.imageBytes != null) {
        _bytes = widget.imageBytes;
        loading = false;
      } else {
        _loadImage();
      }
    } else {
      loading = false;
    }
  }

  Future<void> _loadImage() async {
    final bytes = await File(widget.filePath).readAsBytes();
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      loading = false;
    });
  }

  // 📤 SHARE FILE (IMAGE or PDF)
  Future<void> _shareFile() async {
    LockGate.suspendLock = true;

    await Share.shareXFiles(
      [XFile(widget.filePath)],
      text: widget.documentName,
    );

    await Future.delayed(const Duration(milliseconds: 300));
    LockGate.suspendLock = false;
  }

  // 📄 IMAGE → PDF
  Future<void> _shareAsPdf() async {
    if (_bytes == null) return;

    LockGate.suspendLock = true;

    final pdf = pw.Document();
    final image = pw.MemoryImage(_bytes!);

    pdf.addPage(
      pw.Page(
        build: (_) => pw.Center(
          child: pw.Image(image, fit: pw.BoxFit.contain),
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final pdfFile = File(
      "${dir.path}/${widget.documentName.replaceAll(' ', '_')}.pdf",
    );

    await pdfFile.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(pdfFile.path)],
      text: "${widget.documentName} (PDF)",
    );

    await Future.delayed(const Duration(milliseconds: 300));
    LockGate.suspendLock = false;
  }

  // 🔄 RE-UPLOAD WITH SUCCESS TOAST
  Future<void> _reUpload() async {
    final path = await DocumentUploadService.pickFromDevice();
    if (path == null) return;

    final newDoc = DocumentModel(
      memberId: widget.memberId,
      documentType: widget.documentType,
      customName:
      widget.documentType == null ? widget.documentName : null,
      filePath: path,
    );

    await DocumentStorageService.saveDocument(newDoc);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
        Text("${widget.documentName} document uploaded successfully"),
        duration: const Duration(milliseconds: 700),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // ⏱ tiny delay so toast is visible
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.documentName),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 📄 DOCUMENT VIEW
          Expanded(
            child: Center(
              child: loading
                  ? const CircularProgressIndicator()
                  : isPdf
                  ? PDFView(
                filePath: widget.filePath,
                enableSwipe: true,
                swipeHorizontal: true,
                autoSpacing: true,
                pageSnap: true,
              )
                  : InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Image.memory(
                  _bytes!,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // 🔘 ACTION BUTTONS
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    // 🔄 RE-UPLOAD
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _reUpload,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Re-upload"),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // 📤 SHARE
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _shareFile,
                        icon: const Icon(Icons.share),
                        label: const Text("Share"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // 📄 SHARE AS PDF (ONLY FOR IMAGES)
                    if (!isPdf)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _shareAsPdf,
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text("Share as PDF"),
                        ),
                      ),
                    if (!isPdf) const SizedBox(width: 12),

                    // 🗑 DELETE
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await DocumentStorageService.deleteDocument(
                            widget.memberId,
                            widget.documentType,
                            widget.documentType == null
                                ? widget.documentName
                                : null,
                          );

                          if (!mounted) return;
                          Navigator.pop(context);
                        },
                        icon:
                        const Icon(Icons.delete, color: Colors.red),
                        label: const Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
