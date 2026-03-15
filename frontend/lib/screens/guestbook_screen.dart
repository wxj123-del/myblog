import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../config/theme.dart';
import '../providers/theme_provider.dart';
import '../widgets/nav_bar.dart';
import '../widgets/footer.dart';
import '../widgets/comment_section.dart';

class GuestbookScreen extends StatelessWidget {
  const GuestbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final w = MediaQuery.of(context).size.width;
    final cw = w > 800 ? 800.0 : w;

    return Scaffold(
      body: Column(children: [
        const NavBar(),
        Expanded(child: SingleChildScrollView(child: Column(children: [
          // Banner
          FadeIn(
            duration: const Duration(milliseconds: 600),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              child: Column(children: [
                Icon(Icons.chat_bubble_outline, size: 48, color: const Color(0xFFFF6B9D)),
                const SizedBox(height: 12),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFFF6B9D), Color(0xFFFF8E53)],
                  ).createShader(bounds),
                  child: const Text('\u7559\u8A00\u677F',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                ),
                const SizedBox(height: 8),
                Text('Leave a message, I will read every one of them ✨',
                    style: TextStyle(color: c.textSecondary, fontSize: 14)),
              ]),
            ),
          ),

          // 留言区 - 直接用 CommentSection 的留言板模式
          Center(child: SizedBox(width: cw, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: const CommentSection(isGuestbook: true),
            ),
          ))),

          const SizedBox(height: 24),
          const Footer(),
        ]))),
      ]),
    );
  }
}
