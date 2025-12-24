import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/section_header.dart';
import '../widgets/home_header.dart';
import '../widgets/add_poem_hero_card.dart';
import '../widgets/home_collection_cards.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => context.goNamed('profile'),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFE3E8F0),
              child: Text(
                'أ',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
