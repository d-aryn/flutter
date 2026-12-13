import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/widgets/confirm_dialog.dart';

/// The camera permission flow, asked at the tap — never at startup.
/// Returns the picked file's path, or null (denied, cancelled, …).
Future<String?> takeProfilePhoto(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final status = await Permission.camera.request();
  if (!context.mounted) return null;

  switch (status) {
    case PermissionStatus.granted:
    case PermissionStatus.limited:
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        imageQuality: 85,
      );
      return photo?.path; // null = the user pressed Cancel in the camera
    case PermissionStatus.denied:
      messenger.showSnackBar(
        const SnackBar(content: Text('No camera access — no photo.')),
      );
    case PermissionStatus.permanentlyDenied:
      final open = await confirm(
        context,
        title: 'Camera is off for this app',
        body: 'Turn the camera on in Settings to take a profile photo.',
        yes: 'Open Settings',
      );
      if (open) await openAppSettings();
    case PermissionStatus.restricted:
    case PermissionStatus.provisional:
      messenger.showSnackBar(
        const SnackBar(
          content: Text('The camera is restricted on this device.'),
        ),
      );
  }
  return null;
}
