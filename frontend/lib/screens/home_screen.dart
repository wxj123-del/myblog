import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/nav_bar.dart';
import '../widgets/footer.dart';
import '../widgets/article_card.dart';
import '../config/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _articles = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _api.getArticles(page: 0, size: 6),
        _api.getStats(),
      ]);
      final articlesResult = results[0];
      final statsResult = results[1];
      setState(() {
        _articles = articlesResult['data']?['records'] ?? articlesResult['data']?['content'] ?? articlesResult['data'] ?? [];
        _stats = statsResult['data'] ?? {};
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  c.bg,
                  c.bg,
                  BrandColors.primary.withOpacity(0.05),
                ],
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: NavBar()),
              SliverToBoxAdapter(child: _buildHeroSection(c)),
              SliverToBoxAdapter(child: _buildStatsSection(c)),
              SliverToBoxAdapter(child: _buildArticlesSection(c)),
              const SliverToBoxAdapter(child: Footer()),
            ],
          ),
          // Admin FAB
          if (auth.isAdmin)
            Positioned(
              right: 24,
              bottom: 24,
              child: FloatingActionButton.extended(
                onPressed: () => context.go('/admin/editor'),
                icon: const Icon(Icons.edit),
                label: const Text('写文章'),
                backgroundColor: BrandColors.primary,
                foregroundColor: Colors.black,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(AppColors c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 800),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BrandColors.primary, BrandColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: BrandColors.primary.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'V',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 56,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 800),
                child: Text(
                  "VON's Blog",
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                duration: const Duration(milliseconds: 800),
                child: Text(
                  '探索技术的边界，记录成长的轨迹',
                  style: TextStyle(
                    fontSize: 18,
                    color: c.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              FadeInUp(
                delay: const Duration(milliseconds: 600),
                duration: const Duration(milliseconds: 800),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/articles'),
                      icon: const Icon(Icons.article_outlined),
                      label: const Text('浏览文章'),
                      style: FilledButton.styleFrom(
                        backgroundColor: BrandColors.primary,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/about'),
                      icon: const Icon(Icons.person_outline),
                      label: const Text('关于我'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.text,
                        side: BorderSide(color: c.border),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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

  Widget _buildStatsSection(AppColors c) {
    final stats = [
      ('文章', _stats['articles']?.toString() ?? '0', Icons.article_outlined),
      ('浏览', _formatNumber(_stats['views'] ?? 0), Icons.visibility_outlined),
      ('评论', _stats['comments']?.toString() ?? '0', Icons.comment_outlined),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: stats.map((stat) {
              return Expanded(
                child: FadeInUp(
                  delay: Duration(milliseconds: 100 * stats.indexOf(stat)),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      children: [
                        Icon(stat.$3, color: BrandColors.primary, size: 28),
                        const SizedBox(height: 12),
                        Text(
                          stat.$2,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: c.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stat.$1,
                          style: TextStyle(
                            fontSize: 14,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  String _formatNumber(int num) {
    if (num >= 10000) {
      return '${(num / 10000).toStringAsFixed(1)}w';
    } else if (num >= 1000) {
      return '${(num / 1000).toStringAsFixed(1)}k';
    }
    return num.toString();
  }

  Widget _buildArticlesSection(AppColors c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: BrandColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '最新文章',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: c.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              if (_isLoading)
                _buildLoadingGrid(c)
              else if (_articles.isEmpty)
                _buildEmptyState(c)
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 768;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isMobile ? 1 : 3,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                        childAspectRatio: isMobile ? 1.2 : 0.85,
                      ),
                      itemCount: _articles.length,
                      itemBuilder: (context, index) {
                        return FadeInUp(
                          delay: Duration(milliseconds: 100 * index),
                          child: ArticleCard(article: _articles[index]),
                        );
                      },
                    );
                  },
                ),
              const SizedBox(height: 40),
              OutlinedButton.icon(
                onPressed: () => context.go('/articles'),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('查看全部文章'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: BrandColors.primary,
                  side: const BorderSide(color: BrandColors.primary),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingGrid(AppColors c) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : 3,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: isMobile ? 1.2 : 0.85,
          ),
          itemCount: 6,
          itemBuilder: (context, index) => const ArticleCardSkeleton(),
        );
      },
    );
  }

  Widget _buildEmptyState(AppColors c) {
    return Container(
      padding: const EdgeInsets.all(60),
      child: Column(
        children: [
          Icon(Icons.article_outlined, size: 64, color: c.textSecondary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            '暂无文章',
            style: TextStyle(fontSize: 18, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
