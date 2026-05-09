import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/feed_repository.dart';
import '../model/post_model.dart';

final repositoryProvider = Provider<FeedRepository>((ref) => FeedRepository());

final feedProvider = StateNotifierProvider<FeedNotifier, AsyncValue<List<PostModel>>>(
      (ref) => FeedNotifier(ref.read(repositoryProvider)),
);

// ✅ FIXED: Pass PostModel directly (no postId lookup needed)
final likeProvider = StateNotifierProvider.family<LikeNotifier, void, PostModel>(
      (ref, post) => LikeNotifier(ref.read(repositoryProvider), post),
);

class FeedNotifier extends StateNotifier<AsyncValue<List<PostModel>>> {
  final FeedRepository _repository;

  FeedNotifier(this._repository) : super(const AsyncLoading());

  int _page = 0;
  bool _hasMore = true;
  bool _isLoading = false;

  Future<void> refresh() async {
    print('🔄 Refreshing feed...');
    _page = 0;
    _hasMore = true;
    state = const AsyncLoading();

    try {
      final posts = await _repository.fetchPosts(0);
      print('✅ Loaded ${posts.length} posts');
      state = AsyncData(posts);
    } catch (e, st) {
      print('❌ Refresh error: $e');
      state = AsyncError(e, st);
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || !_hasMore || state.isLoading) return;

    print('📱 Loading more (page $_page)...');
    final currentPosts = state.valueOrNull ?? [];

    try {
      _isLoading = true;
      final newPosts = await _repository.fetchPosts(++_page);

      if (newPosts.isEmpty) {
        _hasMore = false;
        print('📄 No more posts');
        return;
      }

      state = AsyncData([...currentPosts, ...newPosts]);
      print('✅ Loaded ${newPosts.length} more posts');
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      _isLoading = false;
    }
  }

  bool get isLoadingMore => _isLoading;
  bool get hasMore => _hasMore;
}

class LikeNotifier extends StateNotifier<PostModel> {
  final FeedRepository _repository;
  Timer? _debounceTimer;
  bool _isProcessing = false;

  LikeNotifier(this._repository, PostModel post) : super(post);

  Future<void> toggleLike() async {
    if (_isProcessing) return;

    final wasLiked = state.isLiked;
    state = state.copyWith(
      isLiked: !wasLiked,
      likeCount: wasLiked ? state.likeCount - 1 : state.likeCount + 1,
    );

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      try {
        _isProcessing = true;
        final success = await _repository.toggleLike(postId: state.id);

        if (!success) {
          state = state.copyWith(
            isLiked: wasLiked,
            likeCount: wasLiked ? state.likeCount + 1 : state.likeCount - 1,
          );
        }
      } catch (e) {
        state = state.copyWith(
          isLiked: wasLiked,
          likeCount: wasLiked ? state.likeCount + 1 : state.likeCount - 1,
        );
      } finally {
        _isProcessing = false;
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}