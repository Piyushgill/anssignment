import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:high_performance_feed/features/feed/model/post_model.dart';
import 'package:high_performance_feed/features/feed/provider/feed_provider.dart';
import '../feed/model/post_model.dart';
import '../feed/provider/feed_provider.dart';

class DetailScreen extends ConsumerStatefulWidget {
  final PostModel post;
  final String heroTag;

  const DetailScreen({
    super.key,
    required this.post,
    required this.heroTag,
  });

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen>
    with TickerProviderStateMixin {
  bool _showMobile = false;
  bool _showRaw = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_fadeController);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _showMobile = true);
        _fadeController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _downloadRaw() async {
    setState(() => _showRaw = true);
  }

  @override
  Widget build(BuildContext context) {
    final likeNotifier = ref.watch(likeProvider(widget.post).notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // SafeArea for notch/status bar
          SafeArea(
            child: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1️⃣ THUMBNAIL (Hero + Instant cache)
                Hero(
                  tag: widget.heroTag,
                  child: CachedNetworkImage(
                    imageUrl: widget.post.thumbUrl,
                    fit: BoxFit.contain,
                    memCacheWidth: (MediaQuery.of(context).size.width * 0.8).toInt(),
                  ),
                ),
                // 2️⃣ MOBILE (Fade in)
                if (_showMobile)
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: CachedNetworkImage(
                      imageUrl: widget.post.mobileUrl,
                      fit: BoxFit.contain,
                      memCacheWidth: 1080,
                    ),
                  ),
                // 3️⃣ RAW (On-demand)
                if (_showRaw)
                  CachedNetworkImage(
                    imageUrl: widget.post.rawUrl,
                    fit: BoxFit.contain,
                    memCacheWidth: 2160,
                  ),
              ],
            ),
          ),
          // Bottom Controls
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              border: Border(top: BorderSide(color: Colors.grey.shade800)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: () => likeNotifier.toggleLike(),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: widget.post.isLiked
                              ? Colors.red.withOpacity(0.3)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.post.isLiked ? Icons.favorite : Icons.favorite_border,
                          color: widget.post.isLiked ? Colors.red : Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    if (!_showRaw)
                      ElevatedButton.icon(
                        onPressed: _downloadRaw,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.download),
                        label: const Text('High-Res'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.post.likeCount} likes',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}