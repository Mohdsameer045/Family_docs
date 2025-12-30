import 'package:hive/hive.dart';

part 'document_model.g.dart';

@HiveType(typeId: 1)
enum DocumentType {
  @HiveField(0)
  aadhaar,

  @HiveField(1)
  pan,

  @HiveField(2)
  rationCard,

  @HiveField(3)
  voterId,

  @HiveField(4)
  bankPassbook,

  @HiveField(5)
  drivingLicense,

  @HiveField(6)
  incomeCertificate,

  @HiveField(7)
  casteCertificate,

  @HiveField(8)
  ssc,

  @HiveField(9)
  intermediateOrDiploma,

  @HiveField(10)
  birthCertificate,

  @HiveField(11)
  passport,

  @HiveField(12)
  rc,
}

@HiveType(typeId: 2)
class DocumentModel extends HiveObject {
  @HiveField(0)
  String memberId;

  // For predefined documents
  @HiveField(1)
  DocumentType? documentType;

  @HiveField(2)
  String filePath;

  // For custom documents (Add More)
  @HiveField(3)
  String? customName;

  DocumentModel({
    required this.memberId,
    this.documentType,
    required this.filePath,
    this.customName,
  });
}
