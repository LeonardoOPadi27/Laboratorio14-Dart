import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../widgets/recipe_image.dart';

class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen({
    super.key,
    required this.meal,
    required this.isSaved,
    required this.onSave,
  });

  final Meal meal;
  final bool isSaved;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 340,
            pinned: true,
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF32271F),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'meal-${meal.id}',
                    child: RecipeImage(source: meal.imageUrl),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black12,
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(label: Text(meal.category)),
                      Chip(
                        avatar: const Icon(Icons.public, size: 16),
                        label: Text(meal.area),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    meal.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.8,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    title: 'Ingredientes',
                    count: meal.ingredients.length,
                  ),
                  const SizedBox(height: 10),
                  ...meal.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 7),
                            child: CircleAvatar(
                              radius: 3,
                              backgroundColor: Color(0xFFE86A33),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ingredient,
                              style: const TextStyle(fontSize: 15.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const _SectionTitle(title: 'Preparación'),
                  const SizedBox(height: 10),
                  Text(
                    meal.instructions.isEmpty
                        ? 'Preparación no disponible.'
                        : meal.instructions,
                    style: const TextStyle(fontSize: 15.5, height: 1.65),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: FilledButton.icon(
          onPressed: isSaved ? null : onSave,
          icon: Icon(
            isSaved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
          ),
          label: Text(
            isSaved ? 'Ya está en mi recetario' : 'Guardar en mi recetario',
          ),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.count});
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Text('$count', style: TextStyle(color: Colors.grey.shade600)),
        ],
      ],
    );
  }
}
