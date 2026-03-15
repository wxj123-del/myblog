import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../config/theme.dart';

class CommentSection extends StatefulWidget {
  final int? articleId;
  final bool isGuestbook;
  const CommentSection({super.key, this.articleId, this.isGuestbook = false});

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final ApiService _api = ApiService();
  final _contentCtrl = TextEditingController();
  final _nicknameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  List<dynamic> _comments = [];
  bool _loading = true;
  bool _submitting = false;
  int? _replyingTo;
  String? _replyToName;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _nicknameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    try {
      final result = widget.isGuestbook
          ? await _api.getGuestbook()
          : await _api.getArticleComments(widget.articleId!);
      if (mounted) {
        setState(() {
          _comments = result['data']?['records'] ?? result['data']?['content'] ?? [];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) return;

    final auth = context.read<AuthProvider>();
    final nickname = auth.isLoggedIn
        ? (auth.nickname ?? auth.username ?? 'User')
        : _nicknameCtrl.text.trim();
    final email = auth.isLoggedIn
        ? (auth.email ?? '')
        : _emailCtrl.text.trim();

    if (nickname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('\u8BF7\u8F93\u5165\u6635\u79F0')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final body = <String, dynamic>{
        'content': content,
        'nickname': nickname,
        'email': email,
      };

      if (_replyingTo != null) {
        await _api.replyComment(_replyingTo!, body);
      } else if (widget.isGuestbook) {
        await _api.addGuestbookMessage(body);
      } else {
        await _api.addComment(widget.articleId!, body);
      }

      _contentCtrl.clear();
      setState(() { _replyingTo = null; _replyToName = null; });
      await _loadComments();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('\u53D1\u5E03\u6210\u529F\uFF01')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('\u5931\u8D25: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final auth = context.watch<AuthProvider>();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Row(children: [
          Icon(widget.isGuestbook ? Icons.chat_bubble_outline : Icons.comment_outlined, color: c.text, size: 20),
          const SizedBox(width: 8),
          Text('${widget.isGuestbook ? "\u7559\u8A00" : "\u8BC4\u8BBA"} (${_countTotal()})',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: c.text)),
        ]),
        const SizedBox(height: 24),

        // Reply indicator
        if (_replyingTo != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: BrandColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(children: [
              const Icon(Icons.reply, color: BrandColors.primary, size: 16),
              const SizedBox(width: 8),
              Text('\u56DE\u590D $_replyToName', style: const TextStyle(color: BrandColors.primary, fontSize: 13)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() { _replyingTo = null; _replyToName = null; }),
                child: Icon(Icons.close, color: c.textSecondary, size: 16),
              ),
            ]),
          ),

        // Guest fields (only show if not logged in)
        if (!auth.isLoggedIn) ...[
          Row(children: [
            Expanded(child: TextField(
              controller: _nicknameCtrl,
              style: TextStyle(color: c.text, fontSize: 14),
              decoration: InputDecoration(
                hintText: '\u6635\u79F0 *', hintStyle: TextStyle(color: c.textSecondary),
                filled: true, fillColor: c.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: BrandColors.primary)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: TextField(
              controller: _emailCtrl,
              style: TextStyle(color: c.text, fontSize: 14),
              decoration: InputDecoration(
                hintText: '\u90AE\u7BB1\uFF08\u53EF\u9009\uFF09', hintStyle: TextStyle(color: c.textSecondary),
                filled: true, fillColor: c.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: BrandColors.primary)),
              ),
            )),
          ]),
          const SizedBox(height: 12),
        ],

        // Content input
        TextField(
          controller: _contentCtrl,
          maxLines: 3,
          style: TextStyle(color: c.text, fontSize: 14),
          decoration: InputDecoration(
            hintText: widget.isGuestbook ? '\u5199\u4E0B\u4F60\u7684\u7559\u8A00...' : '\u5199\u4E0B\u4F60\u7684\u8BC4\u8BBA...',
            hintStyle: TextStyle(color: c.textSecondary),
            filled: true, fillColor: c.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: BrandColors.primary)),
          ),
        ),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
            auth.isLoggedIn ? '\u4EE5 ${auth.nickname ?? auth.username}' : '\u4EE5\u6E38\u5BA2\u8EAB\u4EFD\u53D1\u8A00',
            style: TextStyle(color: c.textSecondary, fontSize: 12),
          ),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send, size: 16),
            label: Text(_replyingTo != null ? '\u56DE\u590D' : '\u53D1\u8868'),
            style: FilledButton.styleFrom(
              backgroundColor: BrandColors.primary,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ]),

        const SizedBox(height: 24),
        Divider(color: c.border),
        const SizedBox(height: 16),

        // Comments list
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(strokeWidth: 2)))
        else if (_comments.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(children: [
            Icon(Icons.chat_bubble_outline, size: 48, color: c.textSecondary.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('\u6682\u65E0\u8BC4\u8BBA', style: TextStyle(color: c.textSecondary, fontSize: 16)),
            const SizedBox(height: 4),
            Text('\u6210\u4E3A\u7B2C\u4E00\u4E2A\u8BC4\u8BBA\u7684\u4EBA\u5427\uFF01', style: TextStyle(color: c.textSecondary.withOpacity(0.7), fontSize: 13)),
          ])))
        else
          ..._comments.map((item) => _buildCommentGroup(c, item)),
      ]),
    );
  }

  int _countTotal() {
    int total = _comments.length;
    for (var item in _comments) {
      final replies = item['replies'] as List? ?? [];
      total += replies.length;
    }
    return total;
  }

  /// Each item from API is: { "comment": {...}, "replies": [...] }
  Widget _buildCommentGroup(AppColors c, dynamic item) {
    final comment = item['comment'] as Map<String, dynamic>? ?? item;
    final replies = (item['replies'] as List?) ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildSingleComment(c, comment, canReply: true),
        if (replies.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(left: 52, top: 8),
            padding: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: BrandColors.primary.withOpacity(0.2), width: 2)),
            ),
            child: Column(children: replies.map<Widget>((r) =>
              Padding(padding: const EdgeInsets.only(bottom: 12), child: _buildSingleComment(c, r, canReply: false))
            ).toList()),
          ),
      ]),
    );
  }

  Widget _buildSingleComment(AppColors c, Map<String, dynamic> comment, {required bool canReply}) {
    final nickname = comment['nickname'] ?? '\u533F\u540D\u7528\u6237';
    final content = comment['content'] ?? '';
    final createdAt = comment['createdAt'];
    final replyTo = comment['replyToNickname'];
    final id = comment['id'] is int ? comment['id'] as int : int.tryParse(comment['id'].toString()) ?? 0;

    String timeText = '';
    if (createdAt != null) {
      try {
        final date = DateTime.tryParse(createdAt.toString());
        if (date != null) timeText = timeago.format(date, locale: 'zh');
      } catch (_) {
        timeText = createdAt.toString();
      }
    }

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: BrandColors.primary.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Center(child: Text(
          nickname.toString().isNotEmpty ? nickname[0].toUpperCase() : '?',
          style: const TextStyle(color: BrandColors.primary, fontWeight: FontWeight.bold, fontSize: 14),
        )),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(nickname, style: TextStyle(color: c.text, fontSize: 14, fontWeight: FontWeight.w600)),
          if (replyTo != null) ...[
            Text(' → ', style: TextStyle(color: c.textSecondary, fontSize: 13)),
            Text(replyTo, style: const TextStyle(color: BrandColors.accent, fontSize: 13, fontWeight: FontWeight.w500)),
          ],
          const SizedBox(width: 8),
          Text(timeText, style: TextStyle(color: c.textSecondary, fontSize: 12)),
        ]),
        const SizedBox(height: 6),
        Text(content, style: TextStyle(color: c.text, fontSize: 14, height: 1.6)),
        if (canReply) ...[
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => setState(() { _replyingTo = id; _replyToName = nickname; }),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.reply, size: 14, color: c.textSecondary),
              const SizedBox(width: 4),
              Text('\u56DE\u590D', style: TextStyle(color: c.textSecondary, fontSize: 12)),
            ]),
          ),
        ],
      ])),
    ]);
  }
}
