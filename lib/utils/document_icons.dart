import 'package:flutter/material.dart';
import '../models/document_model.dart';

class DocumentIcons {
  static IconData getIcon(DocumentType type) {
    switch (type) {
      case DocumentType.aadhaar:
        return Icons.fingerprint;

      case DocumentType.pan:
        return Icons.credit_card;

      case DocumentType.rationCard:
        return Icons.home;

      case DocumentType.voterId:
        return Icons.how_to_vote;

      case DocumentType.bankPassbook:
        return Icons.account_balance;

      case DocumentType.drivingLicense:
        return Icons.directions_car;

      case DocumentType.incomeCertificate:
        return Icons.receipt_long;

      case DocumentType.casteCertificate:
        return Icons.assignment_ind;

      case DocumentType.ssc:
        return Icons.school;

      case DocumentType.intermediateOrDiploma:
        return Icons.school_outlined;

      case DocumentType.birthCertificate:
        return Icons.cake;

      case DocumentType.passport:
        return Icons.public;

      case DocumentType.rc:
        return Icons.car_rental;
    }
  }

  static String getTitle(DocumentType type) {
    switch (type) {
      case DocumentType.aadhaar:
        return "Aadhaar";

      case DocumentType.pan:
        return "PAN Card";

      case DocumentType.rationCard:
        return "Ration Card";

      case DocumentType.voterId:
        return "Voter ID";

      case DocumentType.bankPassbook:
        return "Bank Passbook";

      case DocumentType.drivingLicense:
        return "Driving License";

      case DocumentType.incomeCertificate:
        return "Income Certificate";

      case DocumentType.casteCertificate:
        return "Caste Certificate";

      case DocumentType.ssc:
        return "SSC";

      case DocumentType.intermediateOrDiploma:
        return "Intermediate / Diploma";

      case DocumentType.birthCertificate:
        return "Birth Certificate";

      case DocumentType.passport:
        return "Passport";

      case DocumentType.rc:
        return "RC Book";
    }
  }
}
