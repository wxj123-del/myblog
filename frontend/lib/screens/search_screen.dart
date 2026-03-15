import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/theme_provider.dart';
import '../widgets/nav_bar.dart';
import '../widgets/article_card.dart';
import '../widgets/footer.dart';
import '../services/api_service.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiService _api = ApiService();
  final _searchCtrl = TextEditingController();
  final _focusNode = FocusNode();

  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  bool _hasSearched = false;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchCtrl.text = widget.initialQuery!;
      _search();
    } else {
      _focusNode.requestFocus();
    }
  }

  Future<void> _search() async {
    final keyword = _searchCtrl.text.trim();
    if (keyword.isEmpty) return;

    setState(() { _loading = true; _hasSearched = true; });

    try {
      final result = await _api.searchArticles(keyword, size: 20);
      if (result['code'] == 200) {
        setState(() {
          _results = List<Map<String, dynamic>>.from(result['data']['records'] ?? []);
          _total = result['data']['total'] ?? 0;
        });
      }
    } catch (e) {
      debugPrint('搜索失败: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = screenWidth > 800 ? 800.0 : screenWidth;

    return Scaffold(
      body: Column(
        children: [
          const NavBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 搜索栏
                  FadeIn(
                    duration: const Duration(milliseconds: 500),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 2,
                          colors: [
                            BrandColors.primary.withOpacity(0.06),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: contentWidth * 0.8,
                          child: Column(
                            children: [
                              Text('搜索文章',
                                style: TextStyle(
                                  color: c.text,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                )),
                              const SizedBox(height: 24),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: BrandColors.primary.withOpacity(0.1),
                                      blurRadius: 20,
                                      spreadRadius: -5,
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  controller: _searchCtrl,
                                  focusNode: _focusNode,
                                  onSubmitted: (_) => _search(),
                                  style: TextStyle(color: c.text, fontSize: 16),
                                  decoration: InputDecoration(
                                    hintText: '搜索标题、内容...',
                                    hintStyle: TextStyle(color: c.textSecondary),
                                    prefixIcon: Icon(Icons.search, color: c.textSecondary),
                                    suffixIcon: _searchCtrl.text.isNotEmpty
                                        ? IconButton(
                                            icon: Icon(Icons.clear, size: 18, color: c.textSecondary),
                                            onPressed: () {
                                              _searchCtrl.clear();
                                              setState(() { _results = []; _hasSearched = false; });
                                            },
                                          )
                                        : null,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                    filled: true,
                                    fillColor: c.card,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: c.border),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: c.border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(color: BrandColors.primary, width: 2),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 搜索结果
                  Center(
                    child: SizedBox(
                      width: contentWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: _loading
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 60),
                                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              )
                            : !_hasSearched
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 60),
                                    child: Column(
                                      children: [
                                        Icon(Icons.search, size: 64,
                                            color: c.textSecondary.withOpacity(0.2)),
                                        const SizedBox(height: 12),
                                        Text('输入关键词开始搜索',
                                            style: TextStyle(color: c.textSecondary)),
                                      ],
                                    ),
                                  )
                                : _results.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 60),
                                        child: Column(
                                          children: [
                                            Icon(Icons.search_off, size: 64,
                                                color: c.textSecondary.withOpacity(0.2)),
                                            const SizedBox(height: 12),
                                            Text('没有找到「${_searchCtrl.text}」相关的文章',
                                                style: TextStyle(color: c.textSecondary)),
                                          ],
                                        ),
                                      )
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 16),
                                            child: Text('找到 $_total 篇相关文章',
                                                style: TextStyle(color: c.textSecondary, fontSize: 14)),
                                          ),
                                          ...List.generate(_results.length, (i) =>
                                            FadeInUp(
                                              delay: Duration(milliseconds: 60 * i),
                                              duration: const Duration(milliseconds: 350),
                                              child: ArticleCard(article: _results[i]),
                                            ),
                                          ),
                                        ],
                                      ),
                      ),
                    ),
                  ),

                  const Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
