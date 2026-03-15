import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/theme_provider.dart';
import '../../services/api_service.dart';

class ArticleEditorScreen extends StatefulWidget {
  final int? articleId;
  const ArticleEditorScreen({super.key, this.articleId});

  @override
  State<ArticleEditorScreen> createState() => _ArticleEditorScreenState();
}

class _ArticleEditorScreenState extends State<ArticleEditorScreen> {
  final ApiService _api = ApiService();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _coverCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  String _category = 'BLOG';
  bool _published = false;
  bool _loading = false;
  bool _saving = false;
  bool _isEdit = false;

  final List<_CatOption> _categories = [
    _CatOption('BLOG', '博客', Icons.article_outlined, BrandColors.primary),
    _CatOption('DAILY', '日常', Icons.wb_sunny_outlined, const Color(0xFFFFB347)),
    _CatOption('TRAVEL', '旅游', Icons.flight_outlined, BrandColors.accent),
    _CatOption('ESSAY', '随笔', Icons.edit_note_outlined, BrandColors.secondary),
    _CatOption('DIARY', '日记', Icons.lock_outline, const Color(0xFFFF6B6B)),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.articleId != null) {
      _isEdit = true;
      _loadArticle();
    }
  }

  Future<void> _loadArticle() async {
    setState(() => _loading = true);
    try {
      final result = await _api.getArticleDetail(widget.articleId!);
      if (result['code'] == 200) {
        final a = result['data'];
        _titleCtrl.text = a['title'] ?? '';
        _contentCtrl.text = a['content'] ?? '';
        _summaryCtrl.text = a['summary'] ?? '';
        _coverCtrl.text = a['coverImage'] ?? '';
        _tagsCtrl.text = a['tags'] ?? '';
        setState(() {
          _category = a['category'] ?? 'BLOG';
          _published = a['published'] == true;
        });
      }
    } catch (e) {
      debugPrint('加载文章失败: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _save({bool publish = false}) async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标题不能为空')),
      );
      return;
    }

    setState(() => _saving = true);

    final article = <String, dynamic>{
      'title': _titleCtrl.text.trim(),
      'content': _contentCtrl.text,
      'summary': _summaryCtrl.text.trim(),
      'coverImage': _coverCtrl.text.trim(),
      'category': _category,
      'tags': _tagsCtrl.text.trim(),
      'published': publish ? true : _published,
    };

    try {
      if (_isEdit) {
        await _api.adminUpdateArticle(widget.articleId!, article);
        if (publish && !_published) {
          await _api.adminTogglePublish(widget.articleId!);
        }
      } else {
        await _api.adminCreateArticle(article);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? '更新成功' : '创建成功')),
        );
        context.go('/admin');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // 顶部操作栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: c.card,
              border: Border(bottom: BorderSide(color: c.border)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.go('/admin'),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back_ios, size: 16, color: c.textSecondary),
                      SizedBox(width: 4),
                      Text('返回', style: TextStyle(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Text(
                  _isEdit ? '编辑文章' : '新建文章',
                  style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                // 保存草稿
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => _save(),
                  icon: const Icon(Icons.save_outlined, size: 16),
                  label: const Text('保存草稿'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.textSecondary,
                    side: BorderSide(color: c.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 10),
                // 发布
                ElevatedButton.icon(
                  onPressed: _saving ? null : () => _save(publish: true),
                  icon: _saving
                      ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.publish, size: 16),
                  label: const Text('发布'),
                ),
              ],
            ),
          ),

          // 编辑器主体
          Expanded(
            child: Row(
              children: [
                // 左侧：编辑区
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 标题
                        TextField(
                          controller: _titleCtrl,
                          style: TextStyle(
                            color: c.text,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: '文章标题...',
                            hintStyle: TextStyle(color: c.textSecondary, fontSize: 28, fontWeight: FontWeight.bold),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                          ),
                          maxLines: null,
                        ),

                        Divider(color: c.border, height: 32),

                        // 内容 (Markdown 编辑器)
                        TextField(
                          controller: _contentCtrl,
                          style: TextStyle(
                            color: c.text,
                            fontSize: 16,
                            height: 1.8,
                            fontFamily: 'monospace',
                          ),
                          decoration: InputDecoration(
                            hintText: '用 Markdown 写下你的内容...\n\n# 一级标题\n## 二级标题\n**加粗** *斜体*\n\n- 列表项\n- 列表项\n\n> 引用文本\n\n```\n代码块\n```',
                            hintStyle: TextStyle(color: c.textSecondary, fontSize: 16, height: 1.8),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                          ),
                          maxLines: null,
                          minLines: 20,
                        ),
                      ],
                    ),
                  ),
                ),

                // 右侧：设置面板
                Container(
                  width: 300,
                  decoration: BoxDecoration(
                    color: c.card,
                    border: Border(left: BorderSide(color: c.border)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('文章设置', style: TextStyle(
                          color: c.text, fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 20),

                        // 栏目选择
                        Text('栏目', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _categories.map((cat) {
                            final isSelected = _category == cat.key;
                            return GestureDetector(
                              onTap: () => setState(() => _category = cat.key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? cat.color.withOpacity(0.15) : c.bg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected ? cat.color.withOpacity(0.5) : c.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(cat.icon, size: 14, color: isSelected ? cat.color : c.textSecondary),
                                    const SizedBox(width: 6),
                                    Text(cat.label,
                                        style: TextStyle(
                                          color: isSelected ? cat.color : c.textSecondary,
                                          fontSize: 13,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                        )),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),

                        // 摘要
                        Text('摘要', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _summaryCtrl,
                          maxLines: 3,
                          style: TextStyle(color: c.text, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: '文章摘要（可选）',
                            hintStyle: TextStyle(color: c.textSecondary),
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 封面图
                        Text('封面图', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _coverCtrl,
                          style: TextStyle(color: c.text, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: '图片 URL（可选）',
                            hintStyle: TextStyle(color: c.textSecondary),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 标签
                        Text('标签', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _tagsCtrl,
                          style: TextStyle(color: c.text, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: '用逗号分隔（可选）',
                            hintStyle: TextStyle(color: c.textSecondary),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),

                        if (_category == 'DIARY') ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B6B).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFFF6B6B).withOpacity(0.3)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.lock_outline, size: 16, color: Color(0xFFFF6B6B)),
                                SizedBox(width: 8),
                                Expanded(child: Text('日记仅管理员可见',
                                    style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 12))),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _summaryCtrl.dispose();
    _coverCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }
}

class _CatOption {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  _CatOption(this.key, this.label, this.icon, this.color);
}
