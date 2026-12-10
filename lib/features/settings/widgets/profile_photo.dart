import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/photo_store.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../settings_model.dart';

/// Avatar that takes a profile photo with the camera (R31).
/// Permission is asked at the tap and every status is handled.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key});

  Future<void> _onTap(BuildContext context) async {
    final status = await Permission.camera.request();
    if (!context.mounted) return;
    switch (status) {
      case PermissionStatus.granted ||
          PermissionStatus.limited ||
          PermissionStatus.provisional:
        await _takePhoto(context);
      case PermissionStatus.denied:
        _snack(context, 'Camera access is needed to take a profile photo.');
      case PermissionStatus.restricted:
        _snack(context, 'The camera is restricted on this device.');
      case PermissionStatus.permanentlyDenied:
        final open = await ConfirmDialog.show(
          context,
          title: 'Camera is blocked',
          message: 'Allow the camera in the system settings to take a profile photo.',
          confirmLabel: 'Open settings',
        );
        if (open) await openAppSettings();
    }
  }

  Future<void> _takePhoto(BuildContext context) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null || !context.mounted) return; // Cancel
    final path = await const PhotoStore().keep(picked.path);
    if (!context.mounted) return;
    await context.read<SettingsModel>().setPhotoPath(path);
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final path = context.select<SettingsModel, String?>((s) => s.photoPath);
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => _onTap(context),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: scheme.primaryContainer,
            foregroundImage: path == null ? null : FileImage(File(path)),
            child: Icon(
              Icons.person_rounded,
              size: 48,
              color: scheme.onPrimaryContainer,
            ),
          ),
          CircleAvatar(
            radius: 16,
            backgroundColor: scheme.primary,
            child: Icon(
              Icons.photo_camera_rounded,
              size: 18,
              color: scheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
