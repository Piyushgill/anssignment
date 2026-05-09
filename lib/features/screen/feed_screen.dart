import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:high_performance_feed/features/feed/provider/feed_provider.dart';
import '../feed/provider/feed_provider.dart';
import '../widget/post_card.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
    Future.microtask(() => ref.read(feedProvider.notifier).refresh());
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 800) {
        ref.read(feedProvider.notifier).loadMore();
      }
    });
  }

  Future<void> _onRefresh() => ref.read(feedProvider.notifier).refresh();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(feedProvider);
    final notifier = ref.watch(feedProvider.notifier);
    final isLoadingMore = notifier.isLoadingMore;

    return Scaffold(
      backgroundColor: Colors.black,
      body: postsAsync.when(
        data: (posts) {
          print('🎨 Rendering ${posts.length} posts'); // Debug log

          if (posts.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => notifier.refresh(),
              child: ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('No posts available', style: TextStyle(
                            color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => notifier.refresh(),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      if (index >= posts.length) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      return PostCard(
                        post: posts[index],
                        heroTag: 'post-${posts[index].id}',
                      );
                    },
                    childCount: posts.length + (isLoadingMore ? 1 : 0),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () =>
        const Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                    'Loading feed...', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
        error: (error, stack) =>
            Scaffold(
              backgroundColor: Colors.black,
              body: RefreshIndicator(
                onRefresh: () => notifier.refresh(),
                child: ListView(
                  children: [
                    const SizedBox(height: 200),
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                              Icons.error_outline, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text('Error: $error',
                              style: const TextStyle(color: Colors.white)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => notifier.refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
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