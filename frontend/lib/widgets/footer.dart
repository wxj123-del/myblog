import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/theme_provider.dart';
import '../config/theme.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  void _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final isDark = context.watch<ThemeProvider>().isDark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Column(children: [
        // ==================== 主体区域 ====================
        Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: LayoutBuilder(builder: (context, box) {
              final mobile = box.maxWidth < 768;
              if (mobile) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _buildBrand(c),
                  const SizedBox(height: 32),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: _buildNav(c, context)),
                    Expanded(child: _buildPlatforms(c)),
                  ]),
                  const SizedBox(height: 32),
                  _buildContact(c),
                ]);
              }
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: _buildBrand(c)),
                const SizedBox(width: 48),
                Expanded(flex: 2, child: _buildNav(c, context)),
                Expanded(flex: 2, child: _buildPlatforms(c)),
                Expanded(flex: 3, child: _buildContact(c)),
              ]);
            }),
          ),
        )),

        // ==================== 底部栏 ====================
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? c.bg : c.cardHover,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 20, runSpacing: 8,
              children: [
                Text('\u00a9 2026 VON\u2019s Blog', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                Text('\u00b7', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                Text('\u7531 Flutter & Spring Boot \u9a71\u52a8', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                Text('\u00b7', style: TextStyle(color: c.textSecondary, fontSize: 13)),
                Text('\u6258\u7ba1\u4e8e Cloudflare Pages + Hetzner', style: TextStyle(color: c.textSecondary, fontSize: 13)),
              ],
            ),
          )),
        ),
      ]),
    );
  }

  // ==================== \u54c1\u724c\u533a ====================
  Widget _buildBrand(AppColors c) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: BrandColors.primary.withOpacity(0.3), width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.network('/images/avatar.jpg', fit: BoxFit.cover, width: 40, height: 40,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(gradient: LinearGradient(colors: [BrandColors.primary, BrandColors.secondary])),
              child: const Center(child: Text('V', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20))),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text("VON's Blog", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.text)),
      ]),
      const SizedBox(height: 16),
      Text(
        '\u4e00\u4e2a\u70ed\u7231\u6280\u672f\u7684\u5168\u6808\u5f00\u53d1\u8005\uff0c\u4e13\u6ce8 Flutter\u3001Spring Boot\u3001HarmonyOS \u5f00\u53d1\u3002\u5206\u4eab\u7f16\u7a0b\u5fc3\u5f97\u3001\u6280\u672f\u6587\u7ae0\u548c\u751f\u6d3b\u611f\u609f\u3002',
        style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.7),
      ),
      const SizedBox(height: 20),
      // \u793e\u4ea4\u56fe\u6807\u884c
      Row(children: [
        _SocialIcon(icon: Icons.code, c: c, onTap: () => _open('https://atomgit.com/VON-')),
        const SizedBox(width: 10),
        _SocialIcon(icon: Icons.article_outlined, c: c, onTap: () => _open('https://blog.csdn.net/2302_80329073?type=blog')),
        const SizedBox(width: 10),
        _SocialIcon(icon: Icons.chat_outlined, c: c, onTap: () => _open('https://mp.weixin.qq.com/cgi-bin/home?t=home/index&token=1168946256&lang=zh_CN')),
        const SizedBox(width: 10),
        _SocialIcon(icon: Icons.music_note_outlined, c: c, onTap: () => _open('https://v.douyin.com/DMCcZid2vag/')),
        const SizedBox(width: 10),
        _SocialIcon(icon: Icons.mail_outline, c: c, onTap: () => _open('mailto:von060104@gmail.com')),
      ]),
    ]);
  }

  // ==================== \u5bfc\u822a\u533a ====================
  Widget _buildNav(AppColors c, BuildContext context) {
    final links = [
      ('\u9996\u9875', '/'),
      ('\u6587\u7ae0\u5217\u8868', '/articles'),
      ('\u7559\u8a00\u677f', '/guestbook'),
      ('\u6d3b\u52a8', '/activity'),
      ('\u5173\u4e8e\u6211', '/about'),
      ('\u641c\u7d22', '/search'),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('\u5bfc\u822a', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.text)),
      const SizedBox(height: 16),
      ...links.map((l) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(
          onTap: () => context.go(l.$2),
          child: Text(l.$1, style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.5)),
        )),
      )),
    ]);
  }

  // ==================== \u5e73\u53f0\u533a ====================
  Widget _buildPlatforms(AppColors c) {
    final platforms = [
      ('CSDN \u535a\u5ba2', 'https://blog.csdn.net/2302_80329073?type=blog'),
      ('AtomGit', 'https://atomgit.com/VON-'),
      ('\u5fae\u4fe1\u516c\u4f17\u53f7', 'https://mp.weixin.qq.com/cgi-bin/home?t=home/index&token=1168946256&lang=zh_CN'),
      ('\u6296\u97f3', 'https://v.douyin.com/DMCcZid2vag/'),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('\u6211\u7684\u5e73\u53f0', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.text)),
      const SizedBox(height: 16),
      ...platforms.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(
          onTap: () => _open(p.$2),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.open_in_new, size: 12, color: c.textSecondary),
            const SizedBox(width: 6),
            Text(p.$1, style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.5)),
          ]),
        )),
      )),
    ]);
  }

  // ==================== \u8054\u7cfb\u533a ====================
  Widget _buildContact(AppColors c) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('\u8054\u7cfb\u65b9\u5f0f', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.text)),
      const SizedBox(height: 16),
      _ContactItem(icon: Icons.mail_outline, label: '\u8c37\u6b4c\u90ae\u7bb1', value: 'von060104@gmail.com', c: c),
      const SizedBox(height: 10),
      _ContactItem(icon: Icons.mail_outline, label: 'QQ\u90ae\u7bb1', value: '2383951268@qq.com', c: c),
      const SizedBox(height: 10),
      _ContactItem(icon: Icons.phone_outlined, label: '\u7535\u8bdd', value: '183****2102', c: c),
      const SizedBox(height: 10),
      _ContactItem(icon: Icons.location_on_outlined, label: '\u5730\u533a', value: '\u4e2d\u56fd', c: c),
    ]);
  }
}

// ==================== \u5b50\u7ec4\u4ef6 ====================

class _SocialIcon extends StatefulWidget {
  final IconData icon; final AppColors c; final VoidCallback onTap;
  const _SocialIcon({required this.icon, required this.c, required this.onTap});
  @override State<_SocialIcon> createState() => _SocialIconState();
}
class _SocialIconState extends State<_SocialIcon> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _h = true),
    onExit: (_) => setState(() => _h = false),
    cursor: SystemMouseCursors.click,
    child: GestureDetector(onTap: widget.onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: _h ? BrandColors.primary.withOpacity(0.15) : widget.c.bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _h ? BrandColors.primary.withOpacity(0.4) : widget.c.border),
      ),
      child: Icon(widget.icon, size: 18, color: _h ? BrandColors.primary : widget.c.textSecondary),
    )),
  );
}

class _ContactItem extends StatelessWidget {
  final IconData icon; final String label; final String value; final AppColors c;
  const _ContactItem({required this.icon, required this.label, required this.value, required this.c});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 16, color: c.textSecondary),
    const SizedBox(width: 8),
    Text(label, style: TextStyle(color: c.textSecondary, fontSize: 12)),
    const SizedBox(width: 6),
    Flexible(child: Text(value, style: TextStyle(color: c.text, fontSize: 13), overflow: TextOverflow.ellipsis)),
  ]);
}
