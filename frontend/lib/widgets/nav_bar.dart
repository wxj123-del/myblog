import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../config/theme.dart';

class NavBar extends StatelessWidget implements PreferredSizeWidget {
  final String? currentRoute;

  const NavBar({super.key, this.currentRoute});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final isDark = context.watch<ThemeProvider>().isDark;
    final auth = context.watch<AuthProvider>();

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: c.bg.withOpacity(0.9),
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              // Logo
              _buildLogo(context, c),
              const Spacer(),
              // Desktop Navigation
              if (MediaQuery.of(context).size.width > 768)
                _buildDesktopNav(context, c, auth),
              // Theme Toggle
              _buildThemeToggle(context, isDark),
              const SizedBox(width: 12),
              // Mobile Menu or User Menu
              if (MediaQuery.of(context).size.width <= 768)
                _buildMobileMenu(context, c, auth)
              else if (auth.isLoggedIn)
                _buildUserMenu(context, c, auth)
              else
                _buildLoginButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context, AppColors c) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go('/'),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BrandColors.primary.withOpacity(0.3), width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                '/images/avatar.jpg',
                fit: BoxFit.cover, width: 36, height: 36,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [BrandColors.primary, BrandColors.secondary],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(child: Text('V', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              "VON's Blog",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: c.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopNav(BuildContext context, AppColors c, AuthProvider auth) {
    final navItems = [
      ('首页', '/'),
      ('文章', '/articles'),
      ('留言板', '/guestbook'),
      ('活动', '/activity'),
      ('关于', '/about'),
    ];

    return Row(
      children: navItems.map((item) {
        final isActive = currentRoute == item.$2;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TextButton(
            onPressed: () => context.go(item.$2),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              foregroundColor: isActive ? BrandColors.primary : c.text,
            ),
            child: Text(
              item.$1,
              style: TextStyle(
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildThemeToggle(BuildContext context, bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: isDark ? 0 : 180),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      builder: (context, rotation, child) {
        return Transform.rotate(
          angle: rotation * 3.14159 / 180,
          child: IconButton(
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
                key: ValueKey(isDark),
                color: isDark ? Colors.orange : BrandColors.secondary,
              ),
            ),
            tooltip: isDark ? '切换到亮色模式' : '切换到暗色模式',
          ),
        );
      },
    );
  }

  Widget _buildMobileMenu(BuildContext context, AppColors c, AuthProvider auth) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.menu, color: c.text),
      color: c.card,
      onSelected: (value) => context.go(value),
      itemBuilder: (context) => [
        const PopupMenuItem(value: '/', child: Text('首页')),
        const PopupMenuItem(value: '/articles', child: Text('文章')),
        const PopupMenuItem(value: '/guestbook', child: Text('留言板')),
        const PopupMenuItem(value: '/activity', child: Text('活动')),
        const PopupMenuItem(value: '/about', child: Text('关于')),
        if (auth.isLoggedIn) ...[
          const PopupMenuDivider(),
          const PopupMenuItem(value: '/profile', child: Text('个人中心')),
          if (auth.isAdmin)
            const PopupMenuItem(value: '/admin', child: Text('管理后台')),
        ],
      ],
    );
  }

  Widget _buildUserMenu(BuildContext context, AppColors c, AuthProvider auth) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 40),
      color: c.card,
      onSelected: (value) {
        if (value == 'logout') {
          auth.logout();
        } else {
          context.go(value);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: '/profile',
          child: Row(
            children: [
              Icon(Icons.person_outline, color: c.text, size: 20),
              const SizedBox(width: 12),
              const Text('个人中心'),
            ],
          ),
        ),
        if (auth.isAdmin)
          PopupMenuItem(
            value: '/admin',
            child: Row(
              children: [
                Icon(Icons.dashboard_outlined, color: c.text, size: 20),
                const SizedBox(width: 12),
                const Text('管理后台'),
              ],
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: BrandColors.error, size: 20),
              const SizedBox(width: 12),
              Text('退出登录', style: TextStyle(color: BrandColors.error)),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: BrandColors.primary.withOpacity(0.2),
              child: Text(
                auth.nickname?.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(
                  color: BrandColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              auth.nickname ?? auth.username ?? 'User',
              style: TextStyle(color: c.text, fontSize: 14),
            ),
            Icon(Icons.arrow_drop_down, color: c.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => context.go('/login'),
      icon: const Icon(Icons.login, size: 18),
      label: const Text('登录'),
      style: FilledButton.styleFrom(
        backgroundColor: BrandColors.primary,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
