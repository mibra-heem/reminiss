import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/services/location_service.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';
import 'package:reminiss/src/map/data/models/location_model.dart';
import 'package:reminiss/src/memory/data/model/memory_model.dart';
import 'package:reminiss/src/memory/presentation/bloc/memory_bloc.dart';
import 'package:reminiss/src/memory/presentation/sections/add_image_section.dart';
import 'package:reminiss/src/memory/presentation/sections/add_memory_form.dart';
import 'package:reminiss/src/memory/presentation/sections/add_memory_header_section.dart';
import 'package:reminiss/src/memory/presentation/sections/select_date_section.dart';
import 'package:reminiss/src/memory/presentation/sections/select_location_section.dart';

class AddMemoryScreen extends StatefulWidget {
  const AddMemoryScreen({super.key});

  @override
  State<AddMemoryScreen> createState() => _AddMemoryScreenState();
}

class _AddMemoryScreenState extends State<AddMemoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form controllers
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _locationController = TextEditingController();

  // Location Coordinates
  double lng = -74.0059;
  double lat = 40.7128;
  String? place;

  File? image;

  // Form state
  DateTime _selectedDate = DateTime.now();

  // bool image != null && image.pa = false;
  final _isLoading = ValueNotifier(false);

  // Form validation
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Add Memory Screen Building ..............');
    print('Image => $image');
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                // Header
                const AddMemoryHeaderSection(),

                // Form Content
                AddMemoryForm(
                  formKey: _formKey,
                  titleController: _titleController,
                  locationController: _locationController,
                  noteController: _noteController,
                  imageSection: StatefulBuilder(
                    builder: (context, refresh) {
                      return AddImageSection(
                        image: image,
                        onImagePicked: (file) {
                          refresh(() {
                            image = file;
                          });
                        },
                      );
                    },
                  ),
                  dateSection: StatefulBuilder(
                    builder: (context, refresh) {
                      return SelectDateSection(
                        onDateSelected: (date) {
                          refresh(() {
                            _selectedDate = date;
                          });
                        },
                        selectedDate: _selectedDate,
                      );
                    },
                  ),
                  locationSection: StatefulBuilder(
                    builder: (context, refresh) {
                      return SelectLocationSection(
                        onFetchLocation: () async {
                          refresh(() {
                            _locationController.text = 'fetching location ...';
                          });
                          final position =
                              await LocationService.getCurrentPosition();

                          final location =
                              await LocationService.getLocationFromLatLng(
                                longitude: position.longitude,
                                latitude: position.latitude,
                              );
                          refresh(() {
                            _locationController.text = location;
                            lng = position.longitude;
                            lat = position.latitude;
                          });
                        },
                        onGetLocationFromMap: (location) {
                          refresh(() {
                            _locationController.text = location.place ?? '';
                          });
                        },
                        locationController: _locationController,
                      );
                    },
                  ),
                ),

                // Save Button
                BlocListener<MemoryBloc, MemoryState>(
                  listener: (context, state) {
                    if (state is AddingMemory) {
                      _isLoading.value = true;
                      debugPrint('Is Loading => ${_isLoading.value}');
                    } else if (state is MemoryAdded) {
                      _isLoading.value = false;
                      debugPrint('Is Loading => ${_isLoading.value}');

                      HapticFeedback.mediumImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('✨ Memory saved successfully!'),
                          backgroundColor: const Color(0xFF42E695),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: const EdgeInsets.all(16),
                        ),
                      );

                      Navigator.of(context).pop();
                    } else if (state is AddMemoryError) {
                      _isLoading.value = false;

                      HapticFeedback.heavyImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('❌ Failed: ${state.message}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading.value
                            ? null
                            : () {
                                if (!_formKey.currentState!.validate()) {
                                  HapticFeedback.lightImpact();
                                  return;
                                }
                                final user =
                                    context.currentUser ?? const LocalUser.empty();
                                final memory = MemoryModel(
                                  userId: user.uid,
                                  title: _titleController.text.trim(),
                                  location: LocationModel(
                                    longitude: lng,
                                    latitude: lat,
                                    place: _locationController.text,
                                  ),
                                  date: _selectedDate,
                                  image: image?.path,
                                  description: _noteController.text.trim(),
                                );

                                context.read<MemoryBloc>().add(
                                  AddMemoryEvent(memory),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: _isLoading.value
                                ? LinearGradient(
                                    colors: [
                                      Colors.grey.shade400,
                                      Colors.grey.shade500,
                                    ],
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFFFF6B9D),
                                      Color(0xFFFF8E8E),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6B9D).withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ValueListenableBuilder(
                            valueListenable: _isLoading,
                            builder: (context, value, child) {
                              return Container(
                                alignment: Alignment.center,
                                child: _isLoading.value
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Save Memory ✨',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
