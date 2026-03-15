import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/theme.dart';
import '../providers/theme_provider.dart';
import '../widgets/nav_bar.dart';
import '../widgets/footer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final w = MediaQuery.of(context).size.width;
    final cw = w > 800 ? 800.0 : w;

    return Scaffold(
      body: Column(children: [
        const NavBar(),
        Expanded(child: SingleChildScrollView(child: Column(children: [
          const SizedBox(height: 48),
          Center(child: SizedBox(width: cw, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // 头像 + 基本信息
              FadeInUp(child: Center(child: Column(children: [
                Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: BrandColors.primary.withOpacity(0.3), blurRadius: 30, spreadRadius: -5)],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    '/images/avatar.jpg',
                    fit: BoxFit.cover, width: 120, height: 120,
                    errorBuilder: (_, __, ___) => Container(
                      width: 120, height: 120,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [BrandColors.primary, BrandColors.secondary],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Center(child: Text('V', style: TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.bold))),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('VON', style: TextStyle(color: c.text, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text('\u5168\u6808\u5f00\u53d1\u8005 & \u63a2\u7d22\u8005', style: TextStyle(color: c.textSecondary, fontSize: 16, letterSpacing: 1)),
                const SizedBox(height: 20),
                // 社交链接
                Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
                  _SocialBtn(icon: Icons.article_outlined, label: 'CSDN', c: c,
                      onTap: () => _launch('https://blog.csdn.net/2302_80329073?type=blog')),
                  _SocialBtn(icon: Icons.code, label: 'AtomGit', c: c,
                      onTap: () => _launch('https://atomgit.com/VON-')),
                  _SocialBtn(icon: Icons.chat_outlined, label: '\u5fae\u4fe1\u516c\u4f17\u53f7', c: c,
                      onTap: () => _launch('https://mp.weixin.qq.com/cgi-bin/home?t=home/index&token=1168946256&lang=zh_CN')),
                  _SocialBtn(icon: Icons.music_note_outlined, label: '\u6296\u97f3', c: c,
                      onTap: () => _launch('https://v.douyin.com/DMCcZid2vag/')),
                  _SocialBtn(icon: Icons.mail_outline, label: '\u90ae\u7bb1', c: c,
                      onTap: () => _launch('mailto:von060104@gmail.com')),
                ]),
              ]))),

              const SizedBox(height: 48),

              // 关于我
              FadeInUp(delay: const Duration(milliseconds: 100), child: _Section(
                title: '\u5173\u4e8e\u6211', icon: Icons.person_outline, c: c,
                child: Text(
                  '\u4e00\u4e2a\u70ed\u7231\u6280\u672f\u7684\u5168\u6808\u5f00\u53d1\u8005\uff0c\u4e13\u6ce8\u4e8e\u79fb\u52a8\u7aef\u4e0e Web \u5f00\u53d1\u3002\n\n'
                  '\u65e5\u5e38\u6d3b\u8dc3\u5728 CSDN \u548c\u5fae\u4fe1\u516c\u4f17\u53f7\uff0c\u5206\u4eab\u6280\u672f\u6587\u7ae0\u4e0e\u5f00\u53d1\u5fc3\u5f97\u3002\n\n'
                  '\u559c\u6b22\u63a2\u7d22\u65b0\u6280\u672f\uff0c\u8bb0\u5f55\u5b66\u4e60\u8fc7\u7a0b\uff0c\u4e5f\u70ed\u8877\u4e8e\u65c5\u884c\u548c\u6444\u5f71\u3002\n\n'
                  '\u8fd9\u4e2a\u535a\u5ba2\u662f\u6211\u7684\u4e2a\u4eba\u7a7a\u95f4\uff0c\u7528\u6765\u6c89\u6dc0\u6280\u672f\u3001\u8bb0\u5f55\u751f\u6d3b\u3001\u5206\u4eab\u6240\u601d\u6240\u60f3\u3002',
                  style: TextStyle(color: c.text, fontSize: 15, height: 1.8),
                ),
              )),

              const SizedBox(height: 24),

              // 技术栈
              FadeInUp(delay: const Duration(milliseconds: 200), child: _Section(
                title: '\u6280\u672f\u6808', icon: Icons.build_outlined, c: c,
                child: Wrap(spacing: 10, runSpacing: 10, children: [
                  _TechChip('Flutter', BrandColors.primary, c),
                  _TechChip('Dart', BrandColors.primary, c),
                  _TechChip('Java', BrandColors.secondary, c),
                  _TechChip('Spring Boot', BrandColors.secondary, c),
                  _TechChip('HarmonyOS', const Color(0xFFFF6B6B), c),
                  _TechChip('Electron', BrandColors.accent, c),
                  _TechChip('MySQL', const Color(0xFFFFB347), c),
                  _TechChip('Docker', BrandColors.primary, c),
                  _TechChip('Git', const Color(0xFFFF6B6B), c),
                  _TechChip('Linux', const Color(0xFFFFB347), c),
                  _TechChip('TypeScript', BrandColors.primary, c),
                  _TechChip('Python', BrandColors.accent, c),
                ]),
              )),

              const SizedBox(height: 24),

              // 我的平台
              FadeInUp(delay: const Duration(milliseconds: 250), child: _Section(
                title: '\u6211\u7684\u5e73\u53f0', icon: Icons.language_outlined, c: c,
                child: Column(children: [
                  _PlatformRow(icon: Icons.article_outlined, name: 'CSDN', url: 'blog.csdn.net/2302_80329073', c: c,
                      onTap: () => _launch('https://blog.csdn.net/2302_80329073?type=blog')),
                  const SizedBox(height: 12),
                  _PlatformRow(icon: Icons.code, name: 'AtomGit', url: 'atomgit.com/VON-', c: c,
                      onTap: () => _launch('https://atomgit.com/VON-')),
                  const SizedBox(height: 12),
                  _PlatformRow(icon: Icons.chat_outlined, name: '\u5fae\u4fe1\u516c\u4f17\u53f7', url: 'mp.weixin.qq.com', c: c,
                      onTap: () => _launch('https://mp.weixin.qq.com/cgi-bin/home?t=home/index&token=1168946256&lang=zh_CN')),
                  const SizedBox(height: 12),
                  _PlatformRow(icon: Icons.music_note_outlined, name: '\u6296\u97f3', url: 'v.douyin.com/DMCcZid2vag', c: c,
                      onTap: () => _launch('https://v.douyin.com/DMCcZid2vag/')),
                ]),
              )),

              const SizedBox(height: 24),

              // 联系方式
              FadeInUp(delay: const Duration(milliseconds: 300), child: _Section(
                title: '\u8054\u7cfb\u65b9\u5f0f', icon: Icons.contact_mail_outlined, c: c,
                child: Column(children: [
                  _ContactRow(icon: Icons.mail_outline, label: '\u8c37\u6b4c\u90ae\u7bb1', value: 'von060104@gmail.com', c: c,
                      onTap: () => _launch('mailto:von060104@gmail.com')),
                  const SizedBox(height: 12),
                  _ContactRow(icon: Icons.mail_outline, label: 'QQ\u90ae\u7bb1', value: '2383951268@qq.com', c: c,
                      onTap: () => _launch('mailto:2383951268@qq.com')),
                  const SizedBox(height: 12),
                  _ContactRow(icon: Icons.phone_outlined, label: '\u7535\u8bdd', value: '183****2102', c: c, onTap: null),
                ]),
              )),

              const SizedBox(height: 24),

              // 里程碑
              FadeInUp(delay: const Duration(milliseconds: 350), child: _Section(
                title: '\u91cc\u7a0b\u7891', icon: Icons.timeline_outlined, c: c,
                child: Column(children: [
                  _TimelineItem(year: '2026', title: "VON's Blog \u4e0a\u7ebf", desc: '\u7528 Flutter Web + Spring Boot \u642d\u5efa\u4e2a\u4eba\u535a\u5ba2\uff0c\u79d1\u6280\u611f\u53cc\u8272\u4e3b\u9898', c: c),
                  _TimelineItem(year: '2025', title: 'HarmonyOS \u5f00\u53d1', desc: '\u63a2\u7d22\u9e3f\u8499\u751f\u6001\uff0cElectron \u8de8\u5e73\u53f0\u9002\u914d HarmonyOS PC', c: c),
                  _TimelineItem(year: '2024', title: '\u5168\u6808\u8fdb\u9636', desc: '\u4ece\u524d\u7aef\u8d70\u5411\u5168\u6808\uff0c\u6df1\u5165 Spring Boot \u540e\u7aef\u5f00\u53d1', c: c, isLast: true),
                ]),
              )),

              const SizedBox(height: 24),

              // 关于本站
              FadeInUp(delay: const Duration(milliseconds: 400), child: _Section(
                title: '\u5173\u4e8e\u672c\u7ad9', icon: Icons.info_outline, c: c,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _InfoRow(label: '\u524d\u7aef', value: 'Flutter Web (Dart)', c: c),
                  _InfoRow(label: '\u540e\u7aef', value: 'Java 17 + Spring Boot 3', c: c),
                  _InfoRow(label: '\u6570\u636e\u5e93', value: 'MySQL 8', c: c),
                  _InfoRow(label: '\u90e8\u7f72', value: 'Cloudflare Pages + Hetzner', c: c),
                  _InfoRow(label: '\u4e3b\u9898', value: '\u81ea\u7814\u79d1\u6280\u611f\u53cc\u8272\u4e3b\u9898\uff08\u6697\u8272/\u4eae\u8272\uff09', c: c),
                  _InfoRow(label: '\u6e90\u7801', value: '\u5373\u5c06\u5f00\u6e90...', c: c),
                ]),
              )),

              const SizedBox(height: 48),
            ]),
          ))),

          const Footer(),
        ]))),
      ]),
    );
  }

  static void _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

// ==================== 子组件 ====================

class _SocialBtn extends StatefulWidget {
  final IconData icon; final String label; final AppColors c; final VoidCallback onTap;
  const _SocialBtn({required this.icon, required this.label, required this.c, required this.onTap});
  @override State<_SocialBtn> createState() => _SocialBtnState();
}
class _SocialBtnState extends State<_SocialBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _h = true),
    onExit: (_) => setState(() => _h = false),
    child: GestureDetector(onTap: widget.onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _h ? BrandColors.primary.withOpacity(0.1) : widget.c.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _h ? BrandColors.primary.withOpacity(0.3) : widget.c.border),
        boxShadow: _h ? [BoxShadow(color: BrandColors.primary.withOpacity(0.1), blurRadius: 12)] : [],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.icon, size: 16, color: _h ? BrandColors.primary : widget.c.textSecondary),
        const SizedBox(width: 6),
        Text(widget.label, style: TextStyle(color: _h ? BrandColors.primary : widget.c.text, fontSize: 13, fontWeight: FontWeight.w500)),
      ]),
    )),
  );
}

class _PlatformRow extends StatefulWidget {
  final IconData icon; final String name; final String url; final AppColors c; final VoidCallback onTap;
  const _PlatformRow({required this.icon, required this.name, required this.url, required this.c, required this.onTap});
  @override State<_PlatformRow> createState() => _PlatformRowState();
}
class _PlatformRowState extends State<_PlatformRow> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _h = true),
    onExit: (_) => setState(() => _h = false),
    child: GestureDetector(onTap: widget.onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _h ? widget.c.cardHover : widget.c.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _h ? BrandColors.primary.withOpacity(0.3) : widget.c.border),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: BrandColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(widget.icon, size: 20, color: BrandColors.primary),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.name, style: TextStyle(color: widget.c.text, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(widget.url, style: TextStyle(color: widget.c.textSecondary, fontSize: 12)),
        ]),
        const Spacer(),
        Icon(Icons.open_in_new, size: 16, color: _h ? BrandColors.primary : widget.c.textSecondary),
      ]),
    )),
  );
}

class _ContactRow extends StatefulWidget {
  final IconData icon; final String label; final String value; final AppColors c; final VoidCallback? onTap;
  const _ContactRow({required this.icon, required this.label, required this.value, required this.c, this.onTap});
  @override State<_ContactRow> createState() => _ContactRowState();
}
class _ContactRowState extends State<_ContactRow> {
  bool _h = false;
  bool _copied = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _h = true),
    onExit: (_) => setState(() => _h = false),
    child: GestureDetector(
      onTap: widget.onTap ?? () {
        Clipboard.setData(ClipboardData(text: widget.value));
        setState(() => _copied = true);
        Future.delayed(const Duration(seconds: 2), () { if (mounted) setState(() => _copied = false); });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _h ? widget.c.cardHover : widget.c.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _h ? BrandColors.primary.withOpacity(0.3) : widget.c.border),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: BrandColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.icon, size: 20, color: BrandColors.primary),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.label, style: TextStyle(color: widget.c.text, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(widget.value, style: TextStyle(color: widget.c.textSecondary, fontSize: 12)),
          ]),
          const Spacer(),
          if (_copied)
            Icon(Icons.check, size: 16, color: BrandColors.accent)
          else
            Icon(widget.onTap != null ? Icons.open_in_new : Icons.copy, size: 16,
                color: _h ? BrandColors.primary : widget.c.textSecondary),
        ]),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  final String title; final IconData icon; final AppColors c; final Widget child;
  const _Section({required this.title, required this.icon, required this.c, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 20, color: BrandColors.primary), const SizedBox(width: 10),
        Text(title, style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 16),
      child,
    ]),
  );
}

class _TechChip extends StatelessWidget {
  final String label; final Color color; final AppColors c;
  const _TechChip(this.label, this.color, this.c);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500)),
  );
}

class _TimelineItem extends StatelessWidget {
  final String year, title, desc; final AppColors c; final bool isLast;
  const _TimelineItem({required this.year, required this.title, required this.desc, required this.c, this.isLast = false});
  @override
  Widget build(BuildContext context) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    SizedBox(width: 60, child: Text(year, style: const TextStyle(color: BrandColors.primary, fontSize: 14, fontWeight: FontWeight.w600))),
    Column(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(
        color: BrandColors.primary, shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: BrandColors.primary.withOpacity(0.3), blurRadius: 6)],
      )),
      if (!isLast) Expanded(child: Container(width: 1.5, color: c.border)),
    ]),
    const SizedBox(width: 16),
    Expanded(child: Padding(padding: EdgeInsets.only(bottom: isLast ? 0 : 24), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(desc, style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.5)),
      ],
    ))),
  ]));
}

class _InfoRow extends StatelessWidget {
  final String label, value; final AppColors c;
  const _InfoRow({required this.label, required this.value, required this.c});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      SizedBox(width: 80, child: Text(label, style: TextStyle(color: c.textSecondary, fontSize: 14))),
      Expanded(child: Text(value, style: TextStyle(color: c.text, fontSize: 14))),
    ]),
  );
}
