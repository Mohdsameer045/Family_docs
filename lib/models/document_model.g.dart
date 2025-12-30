// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DocumentModelAdapter extends TypeAdapter<DocumentModel> {
  @override
  final int typeId = 2;

  @override
  DocumentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DocumentModel(
      memberId: fields[0] as String,
      documentType: fields[1] as DocumentType?,
      filePath: fields[2] as String,
      customName: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DocumentModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.memberId)
      ..writeByte(1)
      ..write(obj.documentType)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.customName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DocumentTypeAdapter extends TypeAdapter<DocumentType> {
  @override
  final int typeId = 1;

  @override
  DocumentType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DocumentType.aadhaar;
      case 1:
        return DocumentType.pan;
      case 2:
        return DocumentType.rationCard;
      case 3:
        return DocumentType.voterId;
      case 4:
        return DocumentType.bankPassbook;
      case 5:
        return DocumentType.drivingLicense;
      case 6:
        return DocumentType.incomeCertificate;
      case 7:
        return DocumentType.casteCertificate;
      case 8:
        return DocumentType.ssc;
      case 9:
        return DocumentType.intermediateOrDiploma;
      case 10:
        return DocumentType.birthCertificate;
      case 11:
        return DocumentType.passport;
      case 12:
        return DocumentType.rc;
      default:
        return DocumentType.aadhaar;
    }
  }

  @override
  void write(BinaryWriter writer, DocumentType obj) {
    switch (obj) {
      case DocumentType.aadhaar:
        writer.writeByte(0);
        break;
      case DocumentType.pan:
        writer.writeByte(1);
        break;
      case DocumentType.rationCard:
        writer.writeByte(2);
        break;
      case DocumentType.voterId:
        writer.writeByte(3);
        break;
      case DocumentType.bankPassbook:
        writer.writeByte(4);
        break;
      case DocumentType.drivingLicense:
        writer.writeByte(5);
        break;
      case DocumentType.incomeCertificate:
        writer.writeByte(6);
        break;
      case DocumentType.casteCertificate:
        writer.writeByte(7);
        break;
      case DocumentType.ssc:
        writer.writeByte(8);
        break;
      case DocumentType.intermediateOrDiploma:
        writer.writeByte(9);
        break;
      case DocumentType.birthCertificate:
        writer.writeByte(10);
        break;
      case DocumentType.passport:
        writer.writeByte(11);
        break;
      case DocumentType.rc:
        writer.writeByte(12);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
