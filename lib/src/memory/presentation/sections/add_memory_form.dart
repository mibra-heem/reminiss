import 'package:flutter/material.dart';
import 'package:reminiss/core/app/widgets/my_field.dart';
import 'package:reminiss/core/extensions/context_extension.dart';

class AddMemoryForm extends StatefulWidget {

  const AddMemoryForm({
    super.key,
    required this.formKey,
    required this.imageSection,
    required this.dateSection,
    required this.titleController,
    required this.locationController,
    required this.noteController,
    required this.locationSection,
  });
  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController locationController;
  final TextEditingController noteController;
  final Widget locationSection;
  final Widget dateSection;
  final Widget imageSection;

  @override
  State<AddMemoryForm> createState() => _AddMemoryFormState();
}

class _AddMemoryFormState extends State<AddMemoryForm> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Select Image Section
              widget.imageSection,
              const SizedBox(height: 32),

              // Memory Title
              Text(
                'Memory Title',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.color.onSurface,
                ),
              ),
              const SizedBox(height: 8),

              MyField(
                controller: widget.titleController,
                hintText: 'Give your memory a beautiful title...',
                prefixIconData: Icons.title_rounded,
                overrideValidator: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title for your memory';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Date Selection
              Text(
                'When did this happen?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.color.onSurface,
                ),
              ),
              const SizedBox(height: 8),

              widget.dateSection,
              const SizedBox(height: 24),

              // Location
              Text(
                'Where was this?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.color.onSurface,
                ),
              ),
              const SizedBox(height: 8),

              widget.locationSection,
              const SizedBox(height: 24),

              // Description (Optional)
              Text(
                'Tell the story (optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.color.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              MyField(
                required: false,
                controller: widget.noteController,
                hintText: 'What made this moment special?',
                prefixIconData: Icons.notes_rounded,
                maxLines: 4,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
