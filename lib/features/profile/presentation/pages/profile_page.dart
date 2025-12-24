import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../../../../config/theme/app_theme.dart';
import '../../../../shared/providers/data_providers.dart';
import '../../../../domain/entities/user_entity.dart';
import '../../../../shared/providers/theme_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileProvider);
    final currentThemeMode = ref.watch(themeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true, // Allow content behind app bar
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'الإشعارات',
            ),
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('حدث خطأ: $err')),
        data: (user) => Stack(
          children: [
            // Ambient Background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [const Color(0xFF0F172A), const Color(0xFF000000)]
                        : [const Color(0xFFF1F5F9), const Color(0xFFFFFFFF)],
                  ),
                ),
              ),
            ),
            // Decorative Blur Circles
            Positioned(
              top: -100,
              right: -50,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            
            // Main Content
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 120, 24, 100),
              child: Column(
                children: [
                   // Profile Header
                   _buildProfileHeader(user, context),
                   
                   const SizedBox(height: 32),
                   
                   // Stats
                   _buildStatsRow(user, context),
                   
                   const SizedBox(height: 32),
                   
                   // Settings Section
                   _buildSettingsSection(context, currentThemeMode),
                   
                   const SizedBox(height: 32),
                   
                   // Logout Button
                   _buildLogoutButton(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserEntity user, BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor,
                Colors.purpleAccent.shade100,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              radius: 50,
              child: Text(
                user.name.isNotEmpty ? user.name[0] : 'U',
                style: GoogleFonts.notoNaskhArabic(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.name,
          style: GoogleFonts.amiri(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
            height: 1.2,
          ),
        ),
        // Text(
        //   '@${user.handle}',
        //   style: GoogleFonts.cairo(
        //     fontSize: 14,
        //     color: Theme.of(context).colorScheme.primary,
        //     fontWeight: FontWeight.w600,
        //   ),
        // ),
      ],
    );
  }

  Widget _buildStatsRow(UserEntity user, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, user.totalCards.toString(), 'بطاقة', Icons.style_outlined),
          Container(height: 40, width: 1, color: Theme.of(context).dividerColor),
          _buildStatItem(context, user.totalCollections.toString(), 'مجموعات', Icons.folder_open_outlined),
          Container(height: 40, width: 1, color: Theme.of(context).dividerColor),
          _buildStatItem(context, user.totalLikes.toString(), 'إعجاب', Icons.favorite_border),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon,
            size: 24,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : AppTheme.primaryColor.withOpacity(0.8)),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(BuildContext context, AppThemeMode currentThemeMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'عام',
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              _buildSettingTile(
                context,
                title: 'الوضع الداكن',
                icon: Icons.dark_mode_outlined,
                color: Colors.indigo,
                trailing: Switch.adaptive(
                  value: Theme.of(context).brightness == Brightness.dark,
                  onChanged: (val) {
                    ref.read(themeProvider.notifier).setAppThemeMode(
                        val ? AppThemeMode.dark : AppThemeMode.light);
                  },
                  activeColor: AppTheme.primaryColor,
                ),
              ),
              const Divider(height: 1, indent: 64),
              _buildSettingTile(
                context,
                title: 'لغة التطبيق',
                icon: Icons.translate,
                color: Colors.orange,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('العربية',
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                            fontSize: 13)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios,
                        size: 14,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.4)),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 64),
               _buildSettingTile(
                context,
                title: 'شارك التطبيق',
                icon: Icons.share_outlined,
                color: Colors.pink,
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      trailing: trailing ??
          Icon(Icons.arrow_forward_ios,
              size: 14,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.grey),
    );
  }
  
  Widget _buildLogoutButton(BuildContext context) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        foregroundColor: Colors.redAccent,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.redAccent.withOpacity(0.05),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.logout_rounded, size: 20),
          const SizedBox(width: 8),
          Text(
            'تسجيل الخروج', 
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
