import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/src/memory/data/model/memory_model.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class MemoryRemoteDataSrc {
  const MemoryRemoteDataSrc();

  Future<void> addMemory(Memory memory);
  Future<void> deleteMemory(List<Memory> memory);
  Future<void> editMemory(Memory memory);
  Future<List<Memory>> getMemories();
}

class MemoryRemoteDataSrcImpl implements MemoryRemoteDataSrc {
  const MemoryRemoteDataSrcImpl({required Supabase supabase})
    : _supabase = supabase;

  final Supabase _supabase;

  @override
  Future<void> addMemory(Memory memory) async {
    try {
      // Upload image first
      final filePath = await uploadMemoryImage(
        memory.image ?? '',
        memory.userId,
      );

      // Prepare map with snake_case keys
      final memoryMap = {
        'user_id': memory.userId,
        'title': memory.title,
        'image': filePath ?? '',
        'date': memory.date.toIso8601String(),
        'location': memory.location.toJson(),
        'description': memory.description,
      };

      debugPrint('Memory Map => $memoryMap');

      final response = await _supabase.client
          .from('memories')
          .insert(memoryMap);

      debugPrint('Response $response');
    } on PostgrestException catch (e) {
      throw ServerException(message: e.message);
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw ServerException(
        message: e.toString(),
        statusCode: 'error-while-inserting-memory',
      );
    }
  }

  @override
  Future<void> deleteMemory(List<Memory> memory) async {
    try {} on ServerException catch (e) {
      throw ServerException(message: e.message);
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      if (kDebugMode) print('.......... Exception $e.........');
      throw ServerException(
        message: e.toString(),
        statusCode: 'error-while-deleting-chat',
      );
    }
  }

  @override
  Future<void> editMemory(Memory memory) async {
    try {} on ServerException catch (e) {
      throw ServerException(message: e.message);
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      if (kDebugMode) print('.......... Exception $e.........');
      throw ServerException(
        message: e.toString(),
        statusCode: 'error-while-deleting-chat',
      );
    }
  }

  @override
  Future<List<Memory>> getMemories() async {
    try {
      // 1. Fetch raw memories
      final data = await _supabase.client.from('memories').select();

      if (data.isEmpty) return [];

      // 2. Convert to models
      final memories = data.map(MemoryModel.fromJson).toList();

      debugPrint('Memories Before Update=> $memories');


      // 3. Collect only non-null image paths
      final imagePaths = memories
          .map((m) => m.image)
          .whereType<String>()
          .toList();

      if (imagePaths.isEmpty) return memories;

      // 4. Fetch signed URLs in one batch
      final signedUrls = await _supabase.client.storage
          .from('memories')
          .createSignedUrls(imagePaths, 3600);

      // 5. Map signed URLs back to memories
      final signedUrlMap = {
        for (var i = 0; i < imagePaths.length; i++)
          imagePaths[i]: signedUrls[i].signedUrl,
      };

      final updatedMemories = memories.map((m) {
        final signedUrl = signedUrlMap[m.image];
        return signedUrl != null ? m.copyWith(image: signedUrl) : m;
      }).toList();

      debugPrint('Updated Memories => $updatedMemories');

      return updatedMemories;
    } on PostgrestException catch (e) {
      throw ServerException(message: e.message);
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      if (kDebugMode) print('.......... Exception $e.........');
      throw ServerException(
        message: e.toString(),
        statusCode: 'error-while-fetching-memories',
      );
    }
  }

  Future<String?> uploadMemoryImage(String localPath, String userId) async {
    final file = File(localPath);

    // Unique path in your bucket
    final fileName =
        '$userId/${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}';

    try {
      // Upload to private bucket
      final filePath = await _supabase.client.storage
          .from('memories')
          .upload(fileName, file);

      return filePath.replaceFirst('memories/', '');
    } on PostgrestException catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw ServerException(message: e.message);
    } catch (e) {
      debugPrint('Image upload error: $e');
      throw ServerException(message: e.toString());
    }
  }
}
