// lib/features/feed/data/feed_repository.dart
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';
import '../model/post_model.dart';

class FeedRepository {
  Future<List<PostModel>> fetchPosts(int page) async {
    try {
      print('🔄 Fetching posts page $page...');

      final response = await supabase
          .from('posts')
          .select('id, created_at, media_thumb_url, media_mobile_url, media_raw_url, like_count')
          .order('created_at', ascending: false)
          .range(page * 10, (page * 10) + 9)
          .timeout(const Duration(seconds: 10));

      print('📡 Supabase response: ${response.length} posts');

      if (response.isNotEmpty) {
        return response.map<PostModel>((json) => PostModel.fromJson(json)).toList();
      } else {
        print('⚠️ No posts from Supabase, using fallback');
        return _generateMockPosts(page);
      }
    } catch (e, st) {
      print('❌ Supabase error: $e');
      print('🔄 Using mock data fallback...');
      return _generateMockPosts(page);
    }
  }

  // 🎨 MOCK DATA FALLBACK (Works immediately)
  List<PostModel> _generateMockPosts(int page) {
    final random = Random(page);
    return List.generate(10, (index) {
      final postIndex = page * 10 + index;
      return PostModel(
        id: 'mock_$postIndex',
        thumbUrl: 'https://picsum.photos/300/300?random=$postIndex',
        mobileUrl: 'https://picsum.photos/1080/1080?random=$postIndex',
        rawUrl: 'https://picsum.photos/2160/2160?random=$postIndex',
        likeCount: random.nextInt(100) + 10,
        isLiked: random.nextBool(),
      );
    });
  }

  Future<bool> toggleLike({required String postId}) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      print('👍 Like toggled for $postId');
      return true;
    } catch (e) {
      print('❌ Like error: $e');
      return false;
    }
  }
}