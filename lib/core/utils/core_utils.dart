import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/app/resources/colors.dart';
import 'package:reminiss/src/memory/presentation/widgets/select_box_option.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoreUtils {
  CoreUtils._();

  static void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: context.theme.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(10),
        ),
      );
  }

  static void showLoading(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (_) {
        return const Center(
          child: CircularProgressIndicator(color: Colours.primary),
        );
      },
    );
  }

  static Future<DateTime?> datePicker({
    required BuildContext context,
    required DateTime selectedDate,
  }) async {
    return showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFFFF6B9D),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  static Future<File?> pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  static Future<File?> pickCameraImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.camera);
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  static String joinIdsWithTimeStamp({
    required String userId,
    required String chatId,
  }) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ids = [userId, chatId]..sort();
    return '${ids.join('_')}_$timestamp';
  }

  static Future<String?> getSignedImageUrl(String filePath) async {
    final supabase = Supabase.instance.client;

    debugPrint('FilePath => $filePath');
    try {
      final signedUrl = await supabase.storage
          .from('memories')
          .createSignedUrl(filePath, 60 * 60); // 1 hour validity

      debugPrint('Signed Url => $signedUrl');

      return signedUrl;
    } catch (e) {
      debugPrint('Signed URL error: $e');
      return null;
    }
  }

  static Future<List<String?>> getSignedImageUrls(
    List<String> filePaths,
  ) async {
    final supabase = Supabase.instance.client;

    debugPrint('File Paths => $filePaths');
    final signedUrls = <String?>[];
    try {
      for (final path in filePaths) {
        final signedUrl = await supabase.storage
            .from('memories')
            .createSignedUrl(path, 60 * 60); // 1 hour validity

        signedUrls.add(signedUrl);
        debugPrint('Signed Url => $signedUrl');
      }

      return signedUrls;
    } catch (e) {
      debugPrint('Signed URL error: $e');
      return [];
    }
  }

  static void showBoxOptions(
    BuildContext context, {
    required String mainTitle,
    required String titleBoxA,
    required String titleBoxB,
    required String subtitleBoxA,
    required String subtitleBoxB,
    required VoidCallback onTapBoxA,
    required VoidCallback onTapBoxB,
    IconData? iconA,
    IconData? iconB,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A3E) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                mainTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SelectBoxOption(
                      icon: iconA ?? Icons.camera_alt_rounded,
                      title: titleBoxA,
                      subtitle: subtitleBoxA,
                      gradient: const [
                        Color(0xFFFF6B9D),
                        Color(0xFFFF8E8E),
                      ],
                      onTap: onTapBoxA,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SelectBoxOption(
                      icon: iconB ?? Icons.photo_library_rounded,
                      title: titleBoxB,
                      subtitle: subtitleBoxB,
                      gradient: const [
                        Color(0xFF667EEA),
                        Color(0xFF764BA2),
                      ],
                      onTap: onTapBoxB,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}
