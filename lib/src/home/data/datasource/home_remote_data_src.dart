import 'package:flutter/material.dart';
import 'package:reminiss/core/errors/exception.dart';
import 'package:reminiss/src/memory/data/model/memory_model.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class HomeRemoteDataSrc {
  const HomeRemoteDataSrc();

  Future<List<Memory>> getLatestMemories();
}

class HomeRemoteDataSrcImpl implements HomeRemoteDataSrc {
  const HomeRemoteDataSrcImpl({required Supabase supabase})
    : _supabase = supabase;

  final Supabase _supabase;

  @override
  Future<List<Memory>> getLatestMemories() async {
    try {
      // 1. Fetch raw memories
      final data = await _supabase.client.from('memories').select().limit(4);

      if (data.isEmpty) return [];

      // 2. Convert to models
      final memories = data.map(MemoryModel.fromJson).toList();

      debugPrint('Memories Before Update => $memories');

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
      print('.......... Exception $e.........');
      throw ServerException(
        message: e.toString(),
        statusCode: 'error-while-fetching-memories',
      );
    }
  }
}
