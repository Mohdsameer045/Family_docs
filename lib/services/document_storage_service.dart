import 'package:hive/hive.dart';
import '../models/document_model.dart';

class DocumentStorageService {
  static const String boxName = 'documentsBox';

  static Future<Box<DocumentModel>> _openBox() async {
    if (!Hive.isBoxOpen(boxName)) {
      return await Hive.openBox<DocumentModel>(boxName);
    }
    return Hive.box<DocumentModel>(boxName);
  }

  // 🔑 Key generator (fixed + custom)
  static String _key(
      String memberId,
      DocumentType? type,
      String? customName,
      ) {
    if (type != null) {
      return "${memberId}_${type.name}";
    }
    return "${memberId}_custom_${customName!}";
  }

  // 💾 SAVE
  static Future<void> saveDocument(DocumentModel doc) async {
    final box = await _openBox();
    await box.put(
      _key(doc.memberId, doc.documentType, doc.customName),
      doc,
    );
  }

  // 📥 GET FIXED DOCUMENT
  static Future<DocumentModel?> getFixedDocument(
      String memberId,
      DocumentType type,
      ) async {
    final box = await _openBox();
    return box.get("${memberId}_${type.name}");
  }

  // 📥 GET CUSTOM DOCUMENTS (ALL)
  static Future<List<DocumentModel>> getCustomDocuments(
      String memberId,
      ) async {
    final box = await _openBox();
    return box.values
        .where((doc) =>
    doc.memberId == memberId && doc.documentType == null)
        .toList();
  }

  // 🗑 DELETE
  static Future<void> deleteDocument(
      String memberId,
      DocumentType? type,
      String? customName,
      ) async {
    final box = await _openBox();
    await box.delete(_key(memberId, type, customName));
  }
}
