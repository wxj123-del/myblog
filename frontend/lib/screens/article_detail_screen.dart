import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/nav_bar.dart';
import '../widgets/footer.dart';
import '../widgets/comment_section.dart';
import '../config/theme.dart';

class ArticleDetailScreen extends StatefulWidget {
  final int articleId;

  const ArticleDetailScreen({super.key, required this.articleId});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final ApiService _api = ApiService();
  dynamic _article;
  bool _isLoading = true;
  bool _isLiked = false;
  int _likeCount = 0;

  @override
  void initState() {
    super.initState();
    _loadArticle();
  }

  Future<void> _loadArticle() async {
    try {
      final result = await _api.getArticleDetail(widget.articleId);
      if (mounted) {
        setState(() {
          _article = result['data'];
          _isLoading = false;
          _likeCount = _article?['likeCount'] ?? _article?['likes'] ?? 0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleLike() async {
    if (_isLiked) return;

    try {
      await _api.likeArticle(widget.articleId);
      setState(() {
        _isLiked = true;
        _likeCount++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('点赞成功')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('点赞失败: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: const NavBar(currentRoute: '/articles'),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(c)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                sliver: _isLoading
                    ? _buildLoadingState(c)
                    : _article == null
                        ? _buildNotFoundState(c)
                        : _buildArticleContent(c),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: CommentSection(articleId: widget.articleId),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: Footer()),
            ],
          ),
          // Admin Edit Button
          if (auth.isAdmin && _article != null)
            Positioned(
              right: 24,
              bottom: 24,
              child: FloatingActionButton.extended(
                onPressed: () => context.go('/admin/editor?id=${_article['id']}'),
                icon: const Icon(Icons.edit),
                label: const Text('编辑文章'),
                backgroundColor: BrandColors.secondary,
                foregroundColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppColors c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            BrandColors.primary.withOpacity(0.1),
            c.bg,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: _isLoading
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 200,
                      height: 24,
                      decoration: BoxDecoration(
                        color: c.textSecondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.textSecondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 300,
                      height: 16,
                      decoration: BoxDecoration(
                        color: c.textSecondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                )
              : _article == null
                  ? const SizedBox()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBreadcrumb(c),
                        const SizedBox(height: 24),
                        Text(
                          _article['title'] ?? '无标题',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: c.text,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildMetaInfo(c),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildBreadcrumb(AppColors c) {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go('/articles'),
            child: Text(
              '文章',
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('/', style: TextStyle(color: c.textSecondary, fontSize: 14)),
        ),
        Text(
          _article?['category'] ?? '未分类',
          style: TextStyle(color: BrandColors.primary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildMetaInfo(AppColors c) {
    final createdAt = _article['createdAt'] ?? _article['createTime'];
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

    return Wrap(
      spacing: 24,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: BrandColors.primary,
              backgroundImage: const NetworkImage('/images/avatar.jpg'),
              onBackgroundImageError: (_, __) {},
              child: const Text('V', style: TextStyle(color: Colors.white, fontSize: 12)),
            ),
            const SizedBox(width: 8),
            Text(
              'VON',
              style: TextStyle(color: c.text, fontSize: 14),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.access_time, size: 16, color: c.textSecondary),
            const SizedBox(width: 4),
            Text(
              timeText,
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.visibility_outlined, size: 16, color: c.textSecondary),
            const SizedBox(width: 4),
            Text(
              '${_article?['viewCount'] ?? _article?['views'] ?? 0}',
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.comment_outlined, size: 16, color: c.textSecondary),
            const SizedBox(width: 4),
            Text(
              '${_article?['commentCount'] ?? 0}',
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ],
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _toggleLike,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isLiked ? Icons.favorite : Icons.favorite_border,
                  size: 16,
                  color: _isLiked ? BrandColors.error : c.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_likeCount',
                  style: TextStyle(
                    color: _isLiked ? BrandColors.error : c.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState(AppColors c) {
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: List.generate(15, (index) {
              return Container(
                width: double.infinity,
                height: 16,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: c.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildNotFoundState(AppColors c) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(60),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 64, color: BrandColors.error),
            const SizedBox(height: 16),
            Text(
              '文章不存在',
              style: TextStyle(fontSize: 18, color: c.text),
            ),
            const SizedBox(height: 8),
            Text(
              '该文章可能已被删除或不存在',
              style: TextStyle(fontSize: 14, color: c.textSecondary),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.go('/articles'),
              child: const Text('返回文章列表'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleContent(AppColors c) {
    final coverImage = _article['coverImage'] ?? _article['cover'];
    final content = _article['content'] ?? '';

    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (coverImage != null && coverImage.toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: coverImage.toString(),
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          height: 200,
                          color: c.cardHover,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          height: 200,
                          color: c.cardHover,
                          child: Icon(Icons.image_not_supported, color: c.textSecondary),
                        ),
                      ),
                    ),
                  ),
                MarkdownBody(
                  data: content,
                  selectable: true,
                  styleSheet: MarkdownStyleSheet(
                    h1: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: c.text,
                    ),
                    h2: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: c.text,
                    ),
                    h3: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                    h4: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                    p: TextStyle(
                      fontSize: 16,
                      height: 1.8,
                      color: c.text,
                    ),
                    blockquote: TextStyle(
                      fontSize: 16,
                      color: c.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                    code: TextStyle(
                      fontSize: 14,
                      fontFamily: 'monospace',
                      backgroundColor: c.bg,
                      color: BrandColors.accent,
                    ),
                    listBullet: TextStyle(color: c.text),
                    tableHead: TextStyle(color: c.text, fontWeight: FontWeight.bold),
                    tableBody: TextStyle(color: c.text),
                    a: const TextStyle(color: BrandColors.primary),
                  ),
                  onTapLink: (text, href, title) async {
                    if (href != null) {
                      final uri = Uri.parse(href);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    }
                  },
                ),
                const SizedBox(height: 32),
                Divider(color: c.border),
                const SizedBox(height: 24),
                _buildTagSection(c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTagSection(AppColors c) {
    final rawTags = _article['tags'];
    final List<String> tags;
    if (rawTags is List) {
      tags = rawTags.cast<String>();
    } else if (rawTags is String && rawTags.isNotEmpty) {
      tags = rawTags.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
    } else {
      tags = [];
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Text(
          '标签：',
          style: TextStyle(color: c.textSecondary, fontSize: 14),
        ),
        ...tags.map((tag) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: BrandColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: BrandColors.primary.withOpacity(0.3)),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                color: BrandColors.primary,
                fontSize: 12,
              ),
            ),
          );
        }),
      ],
    );
  }
}
