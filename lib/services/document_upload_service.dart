import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:flutter/material.dart';

class DocumentUploadService {
  /// 📁 PICK FROM DEVICE (PDF / IMAGE)
  static Future<String?> pickFromDevice() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      return result.files.single.path;
    }
    return null;
  }

  /// 📷 CAPTURE FROM CAMERA (IMAGE ONLY)
  static Future<String?> captureFromCamera() async {
    final picker = ImagePicker();

    final pickedFile =
    await picker.pickImage(source: ImageSource.camera);

    if (pickedFile == null) return null;

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Scan Document',
          toolbarColor: Colors.blue,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Scan Document'),
      ],
    );

    return croppedFile?.path;
  }
}
