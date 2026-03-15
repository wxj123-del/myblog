import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ApiService _api = ApiService();
  String _selectedCategory = 'ALL';
  List<Map<String, dynamic>> _articles = [];
  bool _loading = true;
  int _page = 0;
  int _totalPages = 1;

  final List<_FilterItem> _filters = [
    _FilterItem('ALL', '全部', Icons.dashboard_outlined),
    _FilterItem('BLOG', '博客', Icons.article_outlined),
    _FilterItem('DAILY', '日常', Icons.wb_sunny_outlined),
    _FilterItem('TRAVEL', '旅游', Icons.flight_outlined),
    _FilterItem('ESSAY', '随笔', Icons.edit_note_outlined),
    _FilterItem('DIARY', '日记', Icons.lock_outline),
  ];

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    setState(() => _loading = true);
    try {
      final result = await _api.adminGetArticles(
        category: _selectedCategory == 'ALL' ? null : _selectedCategory,
        page: _page,
        size: 15,
      );
      if (result['code'] == 200) {
        setState(() {
          _articles = List<Map<String, dynamic>>.from(result['data']['records'] ?? []);
          _totalPages = result['data']['totalPages'] ?? 1;
        });
      }
    } catch (e) {
      debugPrint('加载失败: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _togglePublish(int id) async {
    try {
      await _api.adminTogglePublish(id);
      await _loadArticles();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('操作失败: $e')));
      }
    }
  }

  Future<void> _togglePin(int id) async {
    try {
      await _api.adminTogglePin(id);
      await _loadArticles();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('操作失败: $e')));
      }
    }
  }

  Future<void> _deleteArticle(int id) async {
    final c = context.read<ThemeProvider>().colors;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        title: Text('\u786e\u8ba4\u5220\u9664', style: TextStyle(color: c.text)),
        content: Text('\u5220\u9664\u540e\u4e0d\u53ef\u6062\u590d\uff0c\u786e\u8ba4\u5220\u9664\uff1f', style: TextStyle(color: c.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B6B)),
            child: const Text('删除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _api.adminDeleteArticle(id);
        await _loadArticles();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已删除')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final c = context.watch<ThemeProvider>().colors;
    if (!auth.isAdmin) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 64, color: Color(0xFFFF6B6B)),
              const SizedBox(height: 16),
              Text('无权访问', style: TextStyle(color: c.text, fontSize: 18)),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: () => context.go('/'), child: const Text('返回首页')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          // 侧边栏
          Container(
            width: 240,
            decoration: BoxDecoration(
              color: c.card,
              border: Border(right: BorderSide(color: c.border)),
            ),
            child: Column(
              children: [
                // 头部
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: BrandColors.primary.withOpacity(0.3), width: 1.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.network('/images/avatar.jpg', fit: BoxFit.cover, width: 36, height: 36,
                          errorBuilder: (_, __, ___) => Container(
                            decoration: const BoxDecoration(gradient: LinearGradient(colors: [BrandColors.primary, BrandColors.secondary])),
                            child: const Center(child: Text('V', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("VON's Blog", style: TextStyle(color: c.text, fontWeight: FontWeight.w600)),
                          Text('\u7ba1\u7406\u540e\u53f0', style: TextStyle(color: c.textSecondary, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),

                Divider(color: c.border, height: 1),

                // 分类过滤
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        child: Text('\u680f\u76ee', style: TextStyle(color: c.textSecondary, fontSize: 12)),
                      ),
                      ..._filters.map((f) => _SidebarItem(
                        icon: f.icon,
                        label: f.label,
                        isActive: _selectedCategory == f.key,
                        onTap: () {
                          setState(() {
                            _selectedCategory = f.key;
                            _page = 0;
                          });
                          _loadArticles();
                        },
                      )),
                    ],
                  ),
                ),

                const Spacer(),

                // 底部链接
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _SidebarItem(
                        icon: Icons.home_outlined,
                        label: '返回前台',
                        onTap: () => context.go('/'),
                      ),
                      _SidebarItem(
                        icon: Icons.logout_outlined,
                        label: '退出登录',
                        onTap: () async {
                          await auth.logout();
                          if (mounted) context.go('/');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 主内容区
          Expanded(
            child: Column(
              children: [
                // 顶部操作栏
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: c.card,
                    border: Border(bottom: BorderSide(color: c.border)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '文章管理',
                        style: TextStyle(color: c.text, fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: BrandColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('${_articles.length} 篇',
                            style: const TextStyle(color: BrandColors.primary, fontSize: 12)),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => context.go('/admin/editor'),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('新建文章'),
                      ),
                    ],
                  ),
                ),

                // 文章列表
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                      : _articles.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.article_outlined, size: 64, color: c.textSecondary.withOpacity(0.3)),
                                  const SizedBox(height: 12),
                                  Text('暂无文章', style: TextStyle(color: c.textSecondary)),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _articles.length,
                              itemBuilder: (ctx, i) => _ArticleRow(
                                article: _articles[i],
                                onEdit: () => context.go('/admin/editor?id=${_articles[i]['id']}'),
                                onTogglePublish: () => _togglePublish(_articles[i]['id']),
                                onTogglePin: () => _togglePin(_articles[i]['id']),
                                onDelete: () => _deleteArticle(_articles[i]['id']),
                              ),
                            ),
                ),

                // 分页
                if (_totalPages > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.border)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _page > 0
                              ? () { setState(() => _page--); _loadArticles(); }
                              : null,
                          icon: const Icon(Icons.chevron_left),
                          color: c.textSecondary,
                        ),
                        Text('${_page + 1} / $_totalPages',
                            style: TextStyle(color: c.textSecondary)),
                        IconButton(
                          onPressed: _page < _totalPages - 1
                              ? () { setState(() => _page++); _loadArticles(); }
                              : null,
                          icon: const Icon(Icons.chevron_right),
                          color: c.textSecondary,
                        ),
                      ],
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

class _FilterItem {
  final String key;
  final String label;
  final IconData icon;
  _FilterItem(this.key, this.label, this.icon);
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            color: widget.isActive
                ? BrandColors.primary.withOpacity(0.1)
                : _hovering
                    ? c.cardHover
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 18,
                  color: widget.isActive ? BrandColors.primary : c.textSecondary),
              const SizedBox(width: 10),
              Text(widget.label,
                  style: TextStyle(
                    color: widget.isActive ? BrandColors.primary : c.text,
                    fontSize: 14,
                    fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.normal,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleRow extends StatefulWidget {
  final Map<String, dynamic> article;
  final VoidCallback onEdit;
  final VoidCallback onTogglePublish;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const _ArticleRow({
    required this.article,
    required this.onEdit,
    required this.onTogglePublish,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  State<_ArticleRow> createState() => _ArticleRowState();
}

class _ArticleRowState extends State<_ArticleRow> {
  bool _hovering = false;

  static const Map<String, Color> _catColors = {
    'BLOG': BrandColors.primary,
    'DAILY': Color(0xFFFFB347),
    'TRAVEL': BrandColors.accent,
    'ESSAY': BrandColors.secondary,
    'DIARY': Color(0xFFFF6B6B),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final a = widget.article;
    final published = a['published'] == true;
    final pinned = a['pinned'] == true;
    final catColor = _catColors[a['category']] ?? BrandColors.primary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _hovering ? c.cardHover : c.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _hovering ? catColor.withOpacity(0.2) : c.border),
        ),
        child: Row(
          children: [
            // 分类标识
            Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                color: catColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 14),

            // 标题和信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(a['title'] ?? '无标题',
                            style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (pinned)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF8E53).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('置顶', style: TextStyle(color: Color(0xFFFF8E53), fontSize: 10)),
                        ),
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: published
                              ? BrandColors.accent.withOpacity(0.15)
                              : c.textSecondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(published ? '已发布' : '草稿',
                            style: TextStyle(
                              color: published ? BrandColors.accent : c.textSecondary,
                              fontSize: 10,
                            )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${a['category'] ?? ''} · ${a['viewCount'] ?? 0} 次阅读 · ${a['createdAt']?.toString().substring(0, 10) ?? ''}',
                    style: TextStyle(color: c.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),

            // 操作按钮
            if (_hovering) ...[
              _ActionBtn(icon: Icons.edit_outlined, tooltip: '编辑', onTap: widget.onEdit),
              _ActionBtn(
                icon: published ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                tooltip: published ? '取消发布' : '发布',
                onTap: widget.onTogglePublish,
              ),
              _ActionBtn(
                icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
                tooltip: pinned ? '取消置顶' : '置顶',
                onTap: widget.onTogglePin,
              ),
              _ActionBtn(
                icon: Icons.delete_outline,
                tooltip: '删除',
                onTap: widget.onDelete,
                color: const Color(0xFFFF6B6B),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  const _ActionBtn({required this.icon, required this.tooltip, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: color ?? c.textSecondary),
        ),
      ),
    );
  }
}
