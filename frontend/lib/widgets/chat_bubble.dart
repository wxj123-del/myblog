import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../config/theme.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';

class ChatBubble extends StatefulWidget {
  const ChatBubble({super.key});
  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  final List<_ChatMsg> _messages = [];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _api = ApiService();
  bool _sending = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    _controller.clear();
    setState(() {
      _messages.add(_ChatMsg(text, true));
      _sending = true;
    });
    _scrollToBottom();

    try {
      // Build history (last 6 messages)
      final history = <Map<String, String>>[];
      final start = _messages.length > 7 ? _messages.length - 7 : 0;
      for (var i = start; i < _messages.length - 1; i++) {
        history.add({
          'role': _messages[i].isUser ? 'user' : 'assistant',
          'content': _messages[i].text,
        });
      }

      final r = await _api.sendChat(text, history);
      final reply = r['data']?['reply'] ?? '\u6211\u6682\u65f6\u65e0\u6cd5\u56de\u590d\uff0c\u8bf7\u7a0d\u540e\u518d\u8bd5~';

      if (mounted) {
        setState(() {
          _messages.add(_ChatMsg(reply, false));
          _sending = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(_ChatMsg('\u7f51\u7edc\u5f00\u5c0f\u5dee\u4e86 \u{1F605} \u8bf7\u7a0d\u540e\u518d\u8bd5~', false));
          _sending = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;

    return Stack(children: [
      // Chat window
      if (_isOpen)
        Positioned(
          right: 24,
          bottom: 90,
          child: FadeInUp(
            duration: const Duration(milliseconds: 250),
            child: _buildChatWindow(c),
          ),
        ),

      // FAB
      Positioned(
        right: 24,
        bottom: 24,
        child: _buildFab(c),
      ),
    ]);
  }

  Widget _buildFab(AppColors c) {
    return GestureDetector(
      onTap: () => setState(() {
        _isOpen = !_isOpen;
        if (_isOpen && _messages.isEmpty) {
          _messages.add(_ChatMsg(
            '\u5636\uff01\u6211\u662f\u5c0fV \u{1F916} VON\'s Blog \u7684AI\u5c0f\u52a9\u624b\u{ff5e}\n\u6709\u4ec0\u4e48\u60f3\u804a\u7684\u5c3d\u7ba1\u95ee\u6211\uff01',
            false,
          ));
        }
      }),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (_, child) => Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [BrandColors.primary, BrandColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: BrandColors.primary.withOpacity(0.3 + _pulseController.value * 0.2),
                blurRadius: 16 + _pulseController.value * 8,
                spreadRadius: _pulseController.value * 2,
              ),
            ],
          ),
          child: Icon(
            _isOpen ? Icons.close : Icons.smart_toy_outlined,
            color: Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }

  Widget _buildChatWindow(AppColors c) {
    return Container(
      width: 360,
      height: 480,
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [BrandColors.primary, BrandColors.secondary],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
          ),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Text('\u{1F916}', style: TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 10),
            const Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('\u5c0fV \u00b7 AI\u52a9\u624b', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                Text('\u6709\u95ee\u5fc5\u7b54\uff0c\u968f\u65f6\u5728\u7ebf', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            )),
            GestureDetector(
              onTap: () => setState(() => _isOpen = false),
              child: const Icon(Icons.remove, color: Colors.white70, size: 20),
            ),
          ]),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(14),
            itemCount: _messages.length + (_sending ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == _messages.length) {
                // Typing indicator
                return _buildTypingIndicator(c);
              }
              return _buildMessage(c, _messages[i]);
            },
          ),
        ),

        // Input
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Row(children: [
            Expanded(child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: c.border),
              ),
              child: TextField(
                controller: _controller,
                style: TextStyle(color: c.text, fontSize: 14),
                decoration: InputDecoration(
                  hintText: '\u8f93\u5165\u6d88\u606f...',
                  hintStyle: TextStyle(color: c.textSecondary, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onSubmitted: (_) => _send(),
              ),
            )),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _send,
              child: Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [BrandColors.primary, BrandColors.secondary]),
                  borderRadius: BorderRadius.circular(21),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildMessage(AppColors c, _ChatMsg msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!msg.isUser) ...[
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [BrandColors.primary, BrandColors.secondary]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('\u{1F916}', style: TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: msg.isUser
                    ? BrandColors.primary.withOpacity(0.15)
                    : c.card,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
                  bottomRight: Radius.circular(msg.isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: msg.isUser
                      ? BrandColors.primary.withOpacity(0.3)
                      : c.border,
                ),
              ),
              child: Text(
                msg.text,
                style: TextStyle(color: c.text, fontSize: 13, height: 1.5),
              ),
            ),
          ),
          if (msg.isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(AppColors c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [BrandColors.primary, BrandColors.secondary]),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(child: Text('\u{1F916}', style: TextStyle(fontSize: 14))),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
            ),
            border: Border.all(color: c.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _Dot(delay: 0), _Dot(delay: 200), _Dot(delay: 400),
          ]),
        ),
      ]),
    );
  }
}

class _ChatMsg {
  final String text;
  final bool isUser;
  const _ChatMsg(this.text, this.isUser);
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    if (widget.delay > 0) {
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _c.forward();
      });
    }
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 6, height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: BrandColors.primary.withOpacity(0.3 + _c.value * 0.7),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
