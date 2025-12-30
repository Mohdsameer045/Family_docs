import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/family_member.dart';
import 'models/document_model.dart';
import 'app.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 Initialize Hive
  await Hive.initFlutter();

  Hive.registerAdapter(FamilyMemberAdapter());
  Hive.registerAdapter(DocumentTypeAdapter());
  Hive.registerAdapter(DocumentModelAdapter());

  // 📦 Open required boxes
  await Hive.openBox<FamilyMember>('family_members');
  await Hive.openBox<DocumentModel>('documents');

  // 🌗 Load saved theme
  await ThemeService.loadTheme();

  runApp(const FamilyDocsApp());
}
