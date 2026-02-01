import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:diwenek/config/theme/app_theme.dart';
import 'package:diwenek/shared/providers/theme_provider.dart';
import 'package:diwenek/features/auth/presentation/providers/auth_provider.dart';
import 'package:diwenek/features/library/presentation/providers/card_provider.dart';
import 'package:diwenek/features/library/presentation/providers/collection_provider.dart';
import 'package:diwenek/features/auth/domain/entities/user_entity.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authStateProvider);
    final cardsAsync = ref.watch(userCardsProvider);
    final collectionsAsync = ref.watch(userCollectionsProvider);
    
    final currentThemeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        centerTitle: true,
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('حدث خطأ: $err')),
        data: (user) => user == null ? const SizedBox() : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
          child: Column(
            children: [
               // Profile Header
               _buildProfileHeader(user, context),
               
               const SizedBox(height: 32),
               
               // Stats
               _buildStatsRow(
                 context,
                 cardsCount: cardsAsync.valueOrNull?.length ?? 0,
                 collectionsCount: collectionsAsync.valueOrNull?.length ?? 0,
               ),
               
               const SizedBox(height: 32),
               
               // Settings Section
               _buildSettingsSection(context, currentThemeMode),
               
               const SizedBox(height: 32),
               
               // Logout Button
               _buildLogoutButton(context),
            ],
          ),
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
            gradient: const LinearGradient(
              colors: [AppTheme.primaryColor, Color(0xFF5C7CFA)],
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
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              image: user.photoUrl != null 
                ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover)
                : null,
            ),
            child: user.photoUrl == null 
              ? Center(
                  child: Text(
                    user.displayName != null && user.displayName!.isNotEmpty ? user.displayName![0] : user.email[0].toUpperCase(),
                    style: GoogleFonts.notoNaskhArabic(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                )
              : null,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.displayName ?? 'مستخدم ديوانك',
          style: GoogleFonts.amiri(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
            height: 1.2,
          ),
        ),
        Text(
          user.email,
          style: GoogleFonts.cairo(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, {required int cardsCount, required int collectionsCount}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color!.withOpacity(0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, cardsCount.toString(), 'بطاقة', Icons.style_outlined),
          Container(height: 40, width: 1, color: Theme.of(context).dividerColor.withOpacity(0.2)),
          _buildStatItem(context, collectionsCount.toString(), 'مجموعات', Icons.folder_open_outlined),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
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
            'الإعدادات',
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
            color: Theme.of(context).cardTheme.color,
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
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
    );
  }
  
  Widget _buildLogoutButton(BuildContext context) {
    return TextButton(
      onPressed: () => ref.read(authRepositoryProvider).signOut(),
      style: TextButton.styleFrom(
        foregroundColor: Colors.redAccent,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.redAccent.withOpacity(0.05),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.logout_rounded, size: 20),
          SizedBox(width: 8),
          Text(
            'تسجيل الخروج', 
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
