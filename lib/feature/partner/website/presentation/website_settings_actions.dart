import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../helpers/toast.dart';
import '../model/website_settings_models.dart';
import 'controllers/website_settings_controller.dart';
import 'widgets/partner_ui.dart';

/// Picks an image (the gallery by default; tests pass their own).
typedef SettingsImagePicker = Future<XFile?> Function();

/// What the website settings screen's buttons do: check the form, pick
/// images, confirm, run the write on the [controller] and report the
/// outcome (green toast, or red with the server's message). Keeps the
/// screen to layout only.
class WebsiteSettingsActions {
  final BuildContext context;
  final WebsiteSettingsController controller;
  final GlobalKey<FormState> formKey;
  final SettingsImagePicker pickImage;

  WebsiteSettingsActions(this.context, this.controller, {required this.formKey, SettingsImagePicker? pickImage})
      : pickImage = pickImage ?? _pickFromGallery;

  static Future<XFile?> _pickFromGallery() =>
      ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        maxHeight: 2400,
        requestFullMetadata: false, // no photo-library permission prompt on iOS
      );

  /// Checks the form, then saves every field. On success the screen closes
  /// (the website screen reloads); server field errors stay on screen under
  /// their fields.
  Future<void> save() async {
    FocusScope.of(context).unfocus();
    if (!(formKey.currentState?.validate() ?? true)) {
      ToastUtil.showErrorMessage('Please fix the highlighted fields.'.tr);
      return;
    }
    final error = await controller.save();
    if (error == null) {
      ToastUtil.showSuccessMessage('Settings saved.'.tr);
      if (context.mounted) Navigator.pop(context);
      return;
    }
    formKey.currentState?.validate(); // show the server's field messages
    ToastUtil.showErrorMessage(error);
  }

  Future<void> uploadImage(WebsiteImageAsset asset) async {
    final XFile? file;
    try {
      file = await pickImage();
    } catch (_) {
      ToastUtil.showErrorMessage('Could not open your photos. Check the app has permission.'.tr);
      return;
    }
    if (file == null) return; // cancelled
    final bytes = await file.length();
    final error = await controller.uploadImage(asset, filePath: file.path, fileName: file.name, bytes: bytes);
    _report(error, success: (asset == WebsiteImageAsset.logo ? 'Logo updated.' : 'Banner updated.').tr);
  }

  Future<void> removeImage(WebsiteImageAsset asset) async {
    final isLogo = asset == WebsiteImageAsset.logo;
    final ok = await PartnerUi.confirm(
      context,
      title: (isLogo ? 'Remove the logo?' : 'Remove the banner?').tr,
      message: 'Your storefront will show without it until you upload a new one.'.tr,
      confirmLabel: 'Remove'.tr,
      destructive: true,
    );
    if (!ok) return;
    final error = await controller.removeImage(asset);
    _report(error, success: (isLogo ? 'Logo removed.' : 'Banner removed.').tr);
  }

  Future<void> setSmsVerification(bool enabled) async {
    final error = await controller.setSmsVerification(enabled);
    _report(
      error,
      success: (enabled ? 'Customers will confirm COD orders by SMS.' : 'SMS confirmation is off.').tr,
    );
  }

  Future<void> setMaintenance(bool enabled) async {
    String? message;
    if (enabled) {
      message = await PartnerUi.askMaintenanceMessage(context);
      if (message == null) return; // cancelled
    } else {
      final ok = await PartnerUi.confirm(
        context,
        title: 'Turn off maintenance?'.tr,
        message: 'Your storefront will be open to visitors again.'.tr,
        confirmLabel: 'Turn off'.tr,
      );
      if (!ok) return;
    }
    final error = await controller.setMaintenance(enabled, message: message);
    _report(error, success: (enabled ? 'Maintenance mode is on.' : 'Maintenance mode is off.').tr);
  }

  /// Before leaving with unsaved changes; true to leave.
  Future<bool> confirmDiscard() => PartnerUi.confirm(
        context,
        title: 'Discard changes?'.tr,
        message: 'You have changes that are not saved yet.'.tr,
        confirmLabel: 'Discard'.tr,
        destructive: true,
      );

  void _report(String? error, {required String success}) {
    if (error == null) {
      ToastUtil.showSuccessMessage(success);
    } else {
      ToastUtil.showErrorMessage(error);
    }
  }
}
