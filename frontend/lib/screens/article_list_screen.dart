import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../widgets/nav_bar.dart';
import '../widgets/footer.dart';
import '../widgets/article_card.dart';
import '../config/theme.dart';

class _CategoryItem {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  const _CategoryItem(this.key, this.label, this.icon, this.color);
}

class ArticleListScreen extends StatefulWidget {
  const ArticleListScreen({super.key});

  @override
  State<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState extends State<ArticleListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _articles = [];
  String _selectedCategory = 'all';
  String? _selectedTag;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _currentPage = 0;
  bool _hasMore = true;
  List<String> _allTags = [];
  final ScrollController _scrollController = ScrollController();

  static const _categories = [
    _CategoryItem('all',    '\u5168\u90e8',   Icons.grid_view_rounded,   BrandColors.primary),
    _CategoryItem('BLOG',   '\u535a\u5ba2',   Icons.article_outlined,    BrandColors.primary),
    _CategoryItem('DAILY',  '\u65e5\u5e38',   Icons.wb_sunny_outlined,   Color(0xFFFFB347)),
    _CategoryItem('TRAVEL', '\u65c5\u884c',   Icons.flight_outlined,     BrandColors.accent),
    _CategoryItem('ESSAY',  '\u968f\u7b14',   Icons.edit_note_outlined,  BrandColors.secondary),
  ];

  @override
  void initState() {
    super.initState();
    _loadArticles();
    _loadTags();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadTags() async {
    try {
      final tags = await _api.getAllTags();
      if (mounted) setState(() => _allTags = tags);
    } catch (_) {}
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMoreArticles();
      }
    }
  }

  Future<Map<String, dynamic>> _fetchArticles(int page) {
    if (_selectedTag != null) {
      return _api.getArticlesByTag(_selectedTag!, page: page, size: 10);
    } else if (_selectedCategory != 'all') {
      return _api.getArticlesByCategory(_selectedCategory, page: page, size: 10);
    } else {
      return _api.getArticles(page: page, size: 10);
    }
  }

  Future<void> _loadArticles() async {
    setState(() { _isLoading = true; _currentPage = 0; _hasMore = true; });
    try {
      final result = await _fetchArticles(0);
      if (mounted) {
        setState(() {
          _articles = result['data']?['records'] ?? result['data']?['content'] ?? result['data'] ?? [];
          _isLoading = false;
          _hasMore = (result['data']?['last'] == false);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreArticles() async {
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _currentPage + 1;
      final result = await _fetchArticles(nextPage);
      if (mounted) {
        final newArticles = result['data']?['records'] ?? result['data']?['content'] ?? result['data'] ?? [];
        setState(() {
          _articles.addAll(newArticles);
          _currentPage = nextPage;
          _isLoadingMore = false;
          _hasMore = (result['data']?['last'] == false);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  void _onCategoryChanged(String category) {
    if (_selectedCategory == category && _selectedTag == null) return;
    setState(() { _selectedCategory = category; _selectedTag = null; });
    _loadArticles();
  }

  void _onTagChanged(String? tag) {
    if (_selectedTag == tag) {
      // Deselect
      setState(() => _selectedTag = null);
    } else {
      setState(() { _selectedTag = tag; _selectedCategory = 'all'; });
    }
    _loadArticles();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;

    return Scaffold(
      body: Column(children: [
        const NavBar(currentRoute: '/articles'),
        Expanded(child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(c)),
            SliverToBoxAdapter(child: _buildCategoryFilter(c)),
            if (_allTags.isNotEmpty)
              SliverToBoxAdapter(child: _buildTagFilter(c)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              sliver: _isLoading
                  ? _buildLoadingState(c)
                  : _articles.isEmpty
                      ? _buildEmptyState(c)
                      : _buildArticlesGrid(c),
            ),
            if (_isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              ),
            const SliverToBoxAdapter(child: Footer()),
          ],
        )),
      ]),
    );
  }

  Widget _buildHeader(AppColors c) {
    return FadeIn(child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(children: [
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                colors: [BrandColors.primary, BrandColors.accent],
              ).createShader(b),
              child: const Text(
                '\u6587\u7ae0',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '\u5206\u4eab\u6280\u672f\u5fc3\u5f97\uff0c\u8bb0\u5f55\u6210\u957f\u5386\u7a0b',
              style: TextStyle(fontSize: 15, color: c.textSecondary),
            ),
            const SizedBox(height: 28),
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border),
              ),
              child: TextField(
                style: TextStyle(color: c.text, fontSize: 15),
                decoration: InputDecoration(
                  hintText: '\u641c\u7d22\u6587\u7ae0...',
                  hintStyle: TextStyle(color: c.textSecondary, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: c.textSecondary, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    context.go('/search?q=${Uri.encodeComponent(value)}');
                  }
                },
              ),
            ),
          ]),
        ),
      ),
    ));
  }

  Widget _buildCategoryFilter(AppColors c) {
    return FadeInUp(delay: const Duration(milliseconds: 100), child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: _categories.map((cat) {
            final selected = _selectedCategory == cat.key && _selectedTag == null;
            return _CategoryChip(
              item: cat,
              selected: selected,
              colors: c,
              onTap: () => _onCategoryChanged(cat.key),
            );
          }).toList(),
        ),
      ),
    ));
  }

  Widget _buildTagFilter(AppColors c) {
    return FadeInUp(delay: const Duration(milliseconds: 200), child: Padding(
      padding: const EdgeInsets.only(top: 16, left: 24, right: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.local_offer_outlined, size: 14, color: c.textSecondary),
          const SizedBox(width: 6),
          Text('\u6807\u7b7e', style: TextStyle(fontSize: 13, color: c.textSecondary, fontWeight: FontWeight.w500)),
        ]),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: _allTags.map((tag) {
            final selected = _selectedTag == tag;
            return _TagChip(tag: tag, selected: selected, colors: c, onTap: () => _onTagChanged(tag));
          }).toList(),
        ),
      ]),
    ));
  }

  Widget _buildLoadingState(AppColors c) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width < 768 ? 1 : 2,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        childAspectRatio: MediaQuery.of(context).size.width < 768 ? 1.2 : 0.85,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => const ArticleCardSkeleton(),
        childCount: 6,
      ),
    );
  }

  Widget _buildEmptyState(AppColors c) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(60),
        child: Column(children: [
          Icon(Icons.article_outlined, size: 64, color: c.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text('\u6682\u65e0\u6587\u7ae0', style: TextStyle(fontSize: 18, color: c.textSecondary)),
          const SizedBox(height: 8),
          Text(
            _selectedTag != null
                ? '\u6807\u7b7e\u300c$_selectedTag\u300d\u4e0b\u6682\u65e0\u6587\u7ae0'
                : _selectedCategory == 'all'
                    ? '\u8fd8\u6ca1\u6709\u4efb\u4f55\u6587\u7ae0'
                    : '\u8be5\u5206\u7c7b\u4e0b\u6682\u65e0\u6587\u7ae0',
            style: TextStyle(fontSize: 14, color: c.textSecondary.withOpacity(0.7)),
          ),
        ]),
      ),
    );
  }

  Widget _buildArticlesGrid(AppColors c) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width < 768 ? 1 : 2,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        childAspectRatio: MediaQuery.of(context).size.width < 768 ? 1.2 : 0.85,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => FadeInUp(
          delay: Duration(milliseconds: index * 60),
          child: ArticleCard(article: _articles[index]),
        ),
        childCount: _articles.length,
      ),
    );
  }
}

// ==================== 分类标签 ====================
class _CategoryChip extends StatefulWidget {
  final _CategoryItem item;
  final bool selected;
  final AppColors colors;
  final VoidCallback onTap;
  const _CategoryChip({required this.item, required this.selected, required this.colors, required this.onTap});
  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final cat = widget.item;
    final selected = widget.selected;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? cat.color.withOpacity(0.15)
                : _hovering ? c.cardHover : c.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? cat.color.withOpacity(0.5) : c.border,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected ? [
              BoxShadow(color: cat.color.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 2)),
            ] : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(cat.icon, size: 16, color: selected ? cat.color : c.textSecondary),
            const SizedBox(width: 6),
            Text(cat.label, style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? cat.color : c.text,
            )),
          ]),
        ),
      ),
    );
  }
}

// ==================== 标签筛选 ====================
class _TagChip extends StatefulWidget {
  final String tag;
  final bool selected;
  final AppColors colors;
  final VoidCallback onTap;
  const _TagChip({required this.tag, required this.selected, required this.colors, required this.onTap});
  @override
  State<_TagChip> createState() => _TagChipState();
}

class _TagChipState extends State<_TagChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final selected = widget.selected;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? BrandColors.primary.withOpacity(0.12)
                : _hovering ? c.cardHover : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? BrandColors.primary.withOpacity(0.5) : c.border.withOpacity(0.6),
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('#', style: TextStyle(
              fontSize: 12,
              color: selected ? BrandColors.primary : c.textSecondary,
              fontWeight: FontWeight.w600,
            )),
            const SizedBox(width: 3),
            Text(widget.tag, style: TextStyle(
              fontSize: 12,
              color: selected ? BrandColors.primary : c.text,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            )),
          ]),
        ),
      ),
    );
  }
}
