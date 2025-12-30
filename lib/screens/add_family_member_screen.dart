import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import '../models/family_member.dart';
import '../app.dart'; // LockGate

class AddFamilyMemberScreen extends StatefulWidget {
  final FamilyMember? member;

  const AddFamilyMemberScreen({super.key, this.member});

  @override
  State<AddFamilyMemberScreen> createState() =>
      _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final _nameController = TextEditingController();
  final _relationController = TextEditingController();
  String? _photoPath;

  @override
  void initState() {
    super.initState();

    if (widget.member != null) {
      _nameController.text = widget.member!.name;
      _relationController.text = widget.member!.relation;
      _photoPath = widget.member!.imagePath;
    }
  }

  /// 📸 Pick + Crop Image (NO PIN – FINAL FIX)
  Future<void> _pickImage() async {
    final picker = ImagePicker();

    // 🔐 Tell LockGate this is a trusted flow
    LockGate.suspendLock = true;
    LockGate.ignoreUntil =
        DateTime.now().add(const Duration(seconds: 3));

    final pickedFile =
    await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) {
      LockGate.suspendLock = false;
      return;
    }

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.blue,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          statusBarColor: Colors.blue, // avoids notch overlap
        ),
        IOSUiSettings(
          title: 'Crop Image',
          aspectRatioLockEnabled: true,
        ),
      ],
    );

    // ⏳ absorb lifecycle noise after crop
    await Future.delayed(const Duration(milliseconds: 300));

    LockGate.suspendLock = false;

    if (!mounted || croppedFile == null) return;

    setState(() {
      _photoPath = croppedFile.path;
    });
  }

  /// 💾 Save / Update Member
  Future<void> _saveMember() async {
    final name = _nameController.text.trim();
    final relation = _relationController.text.trim();

    if (name.isEmpty || relation.isEmpty || _photoPath == null) return;

    final box = Hive.box<FamilyMember>('family_members');

    if (widget.member == null) {
      await box.add(
        FamilyMember(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          relation: relation,
          imagePath: _photoPath!,
        ),
      );
    } else {
      final index = widget.member!.key as int;

      await box.putAt(
        index,
        FamilyMember(
          id: widget.member!.id,
          name: name,
          relation: relation,
          imagePath: _photoPath!,
        ),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? "Edit Family Member" : "Add Family Member",
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 48,
                backgroundColor:
                Theme.of(context).colorScheme.primaryContainer,
                backgroundImage:
                _photoPath != null ? FileImage(File(_photoPath!)) : null,
                child: _photoPath == null
                    ? Icon(
                  Icons.camera_alt,
                  size: 30,
                  color: Theme.of(context)
                      .colorScheme
                      .onPrimaryContainer,
                )
                    : null,
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: _relationController,
              decoration: const InputDecoration(labelText: "Relation"),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveMember,
                child: Text(
                  isEditing ? "Update Member" : "Save Member",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
