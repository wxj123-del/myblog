import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/theme_provider.dart';
import '../config/theme.dart';

class ArticleCard extends StatefulWidget {
  final dynamic article;
  final bool compact;

  const ArticleCard({
    super.key,
    required this.article,
    this.compact = false,
  });

  @override
  State<ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<ArticleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final article = widget.article;
    final id = article['id'] is int ? article['id'] : int.tryParse(article['id'].toString()) ?? 0;
    final title = article['title'] ?? '无标题';
    final summary = article['summary'] ?? article['content']?.toString().substring(0, (article['content']?.toString().length ?? 0).clamp(0, 100)) ?? '';
    final category = article['category'] ?? '未分类';
    final viewCount = article['viewCount'] ?? article['views'] ?? 0;
    final commentCount = article['commentCount'] ?? 0;
    final createdAt = article['createdAt'] ?? article['createTime'];
    final coverImage = article['coverImage'] ?? article['cover'];
    final isPinned = article['isPinned'] ?? article['pinned'] ?? false;

    final cardContent = Container(
      decoration: BoxDecoration(
        color: _isHovered ? c.cardHover : c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [
          if (_isHovered)
            BoxShadow(
              color: c.glow,
              blurRadius: 20,
              spreadRadius: 2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: widget.compact
            ? _buildCompactLayout(c, title, summary, category, viewCount, commentCount, createdAt, isPinned)
            : _buildFullLayout(c, title, summary, category, viewCount, commentCount, createdAt, coverImage, isPinned),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go('/articles/$id'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: _isHovered
              ? (Matrix4.identity()..translate(0, -4))
              : Matrix4.identity(),
          child: cardContent,
        ),
      ),
    );
  }

  Widget _buildCompactLayout(
    AppColors c,
    String title,
    String summary,
    String category,
    dynamic viewCount,
    dynamic commentCount,
    dynamic createdAt,
    bool isPinned,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildCategoryChip(c, category),
              const Spacer(),
              if (isPinned)
                const Icon(Icons.push_pin, color: BrandColors.accent, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            summary,
            style: TextStyle(
              fontSize: 14,
              color: c.textSecondary,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          _buildMetaRow(c, viewCount, createdAt, commentCount: commentCount),
        ],
      ),
    );
  }

  Widget _buildFullLayout(
    AppColors c,
    String title,
    String summary,
    String category,
    dynamic viewCount,
    dynamic commentCount,
    dynamic createdAt,
    dynamic coverImage,
    bool isPinned,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (coverImage != null && coverImage.toString().isNotEmpty)
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: coverImage.toString(),
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: c.cardHover,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: c.cardHover,
                    child: Icon(Icons.image_not_supported, color: c.textSecondary),
                  ),
                ),
              ),
              if (isPinned)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: BrandColors.accent.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.push_pin, color: Colors.black, size: 12),
                        SizedBox(width: 4),
                        Text(
                          '置顶',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (coverImage == null || coverImage.toString().isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      _buildCategoryChip(c, category),
                      const Spacer(),
                      if (isPinned)
                        const Icon(Icons.push_pin, color: BrandColors.accent, size: 16),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildCategoryChip(c, category),
                ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                summary,
                style: TextStyle(
                  fontSize: 14,
                  color: c.textSecondary,
                  height: 1.6,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              _buildMetaRow(c, viewCount, createdAt, commentCount: commentCount),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(AppColors c, String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: BrandColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BrandColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        category,
        style: const TextStyle(
          color: BrandColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMetaRow(AppColors c, dynamic viewCount, dynamic createdAt, {dynamic commentCount}) {
    String timeText = '';
    if (createdAt != null) {
      try {
        final date = DateTime.tryParse(createdAt.toString());
        if (date != null) {
          timeText = timeago.format(date, locale: 'zh_CN');
        }
      } catch (e) {
        timeText = createdAt.toString();
      }
    }

    return Row(
      children: [
        Icon(Icons.remove_red_eye_outlined, size: 14, color: c.textSecondary),
        const SizedBox(width: 4),
        Text(
          '${viewCount ?? 0}',
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
        const SizedBox(width: 16),
        Icon(Icons.comment_outlined, size: 14, color: c.textSecondary),
        const SizedBox(width: 4),
        Text(
          '${commentCount ?? 0}',
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
        const SizedBox(width: 16),
        Icon(Icons.access_time, size: 14, color: c.textSecondary),
        const SizedBox(width: 4),
        Text(
          timeText,
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Skeleton loading card for articles
class ArticleCardSkeleton extends StatelessWidget {
  final bool compact;

  const ArticleCardSkeleton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: ShimmerEffect(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 24,
                decoration: BoxDecoration(
                  color: c.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 20,
                decoration: BoxDecoration(
                  color: c.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height: 16,
                decoration: BoxDecoration(
                  color: c.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 200,
                height: 16,
                decoration: BoxDecoration(
                  color: c.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 14,
                    decoration: BoxDecoration(
                      color: c.textSecondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 60,
                    height: 14,
                    decoration: BoxDecoration(
                      color: c.textSecondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer effect widget for loading states
class ShimmerEffect extends StatefulWidget {
  final Widget child;

  const ShimmerEffect({super.key, required this.child});

  @override
  State<ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                Colors.grey.shade300.withOpacity(0.3),
                Colors.grey.shade100.withOpacity(0.6),
                Colors.grey.shade300.withOpacity(0.3),
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: const Alignment(-1.0, -0.3),
              end: const Alignment(1.0, 0.3),
              transform: _SlidingGradientTransform(_controller.value),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double progress;

  const _SlidingGradientTransform(this.progress);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      bounds.width * (progress * 2 - 1),
      0,
      0,
    );
  }
}
