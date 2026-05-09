import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:high_performance_feed/features/feed/model/post_model.dart';
import 'package:high_performance_feed/features/feed/provider/feed_provider.dart';
import 'package:high_performance_feed/features/screen/detail_screen.dart';
import '../screen/detail_screen.dart';
import '../feed/model/post_model.dart';
import '../feed/provider/feed_provider.dart';

class PostCard extends ConsumerWidget {
  final PostModel post;
  final String heroTag;

  const PostCard({
    super.key,
    required this.post,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likeNotifier = ref.watch(likeProvider(post).notifier);

    return GestureDetector(
      onTap: () => _navigateToDetail(context),
      child: RepaintBoundary(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 40,
                spreadRadius: 8,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: Hero(
                  tag: heroTag,
                  child: CachedNetworkImage(
                    imageUrl: post.thumbUrl,
                    height: 280,
                    fit: BoxFit.cover,
                    memCacheWidth: 360,
                    placeholder: (context, url) => Container(
                      height: 280,
                      color: Colors.grey.shade800,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 280,
                      color: Colors.grey.shade800,
                      child: const Icon(Icons.broken_image, size: 50, color: Colors.white54),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${post.likeCount.toString().padLeft(2, "0")} likes',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => likeNotifier.toggleLike(),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: post.isLiked ? Colors.red.withOpacity(0.2) : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          post.isLiked ? Icons.favorite : Icons.favorite_border,
                          color: post.isLiked ? Colors.red : Colors.white70,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(post: post, heroTag: heroTag),
      ),
    );
  }
}