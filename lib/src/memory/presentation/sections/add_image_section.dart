import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/utils/core_utils.dart';

class AddImageSection extends StatefulWidget {
  const AddImageSection({
    required this.onImagePicked,
    required this.image,
    super.key,
  });

  final File? image;
  final Function(File) onImagePicked;

  @override
  State<AddImageSection> createState() => _AddImageSectionState();
}

class _AddImageSectionState extends State<AddImageSection> {
  @override
  Widget build(BuildContext context) {
    debugPrint('Add Image Section Building ..............');

    final image = widget.image;
    return GestureDetector(
      onTap: () {
        CoreUtils.showBoxOptions(
          context,
          mainTitle: 'Add Photo',
          titleBoxA: 'Camera',
          subtitleBoxA: 'Take a photo',
          titleBoxB: 'Gallery',
          subtitleBoxB: 'Choose from gallery',
          onTapBoxA: () async {
            Navigator.pop(context);
            HapticFeedback.lightImpact();
            final file = await CoreUtils.pickCameraImage();
            if (file != null) {
              widget.onImagePicked(file);
            }
          },
          onTapBoxB: () async {
            Navigator.pop(context);
            HapticFeedback.lightImpact();

            final file = await CoreUtils.pickImage();
            if (file != null) {
              widget.onImagePicked(file);
            }
          },
        );
      },
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF1A1A3E).withOpacity(0.8)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: image != null && image.path != ''
                ? const Color(0xFFFF6B9D)
                : (context.isDark
                      ? Colors.white.withOpacity(0.1)
                      : const Color(0xFFE8ECFF)),
            width: image != null && image.path != '' ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: image != null && image.path != ''
                  ? const Color(0xFFFF6B9D).withOpacity(0.2)
                  : (context.isDark
                        ? Colors.black.withOpacity(0.3)
                        : const Color(0xFF6B73FF).withOpacity(0.08)),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: image != null && image.path != ''
            ? Stack(
                children: [
                  // Simulated photo preview
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF6B9D),
                          Color(0xFFFF8E8E),
                          Color(0xFFFFB347),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image(
                          image: FileImage(image),
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  // Change photo button
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B9D), Color(0xFFFF8E8E)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Add Photo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: context.color.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to capture or choose from gallery',
                    style: TextStyle(
                      fontSize: 14,
                      color: context.color.onSurface.withOpacity(0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}
