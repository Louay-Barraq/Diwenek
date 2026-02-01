import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:diwenek/features/auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/section_header.dart';
import '../widgets/home_header.dart';
import '../widgets/add_poem_hero_card.dart';
import '../widgets/home_collection_cards.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => context.goNamed('profile'),
            child: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
              child: user?.photoUrl == null
                  ? Icon(Icons.person_rounded, color: Theme.of(context).primaryColor, size: 20)
                  : null,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
            color: Theme.of(context).colorScheme.onSurface,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header
              const HomeHeader(),
              const SizedBox(height: 24),

              // Hero Card: Add New Poem
              AddPoemHeroCard(
                onTap: () => context.pushNamed('addContent'),
              ),
              const SizedBox(height: 32),

              // Your Collections Section
              SectionHeader(
                title: 'مجموعاتك',
                onSeeAll: () {
                  context.goNamed('collections');
                },
              ),
              const HomeCollectionCards(),

              // Spacing for Bottom Nav
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
