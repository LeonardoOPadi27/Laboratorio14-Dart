import 'package:flutter/material.dart';

import '../models/saved_recipe.dart';
import '../widgets/recipe_image.dart';

class SavedRecipeDetailScreen extends StatelessWidget {
  const SavedRecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedRecipe recipe;
  final Future<bool> Function() onEdit;
  final Future<bool> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final ingredients = recipe.ingredients
        .split('\n')
        .where((item) => item.trim().isNotEmpty)
        .toList();
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 310,
            pinned: true,
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF32271F),
            actions: [
              IconButton(
                tooltip: 'Editar',
                onPressed: () async {
                  final changed = await onEdit();
                  if (changed && context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Eliminar',
                onPressed: () async {
                  final deleted = await onDelete();
                  if (deleted && context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(source: recipe.imageUrl),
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
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 42),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text(recipe.category)),
                      Chip(
                        avatar: const Icon(Icons.public, size: 16),
                        label: Text(recipe.area),
                      ),
                      Chip(
                        avatar: const Icon(Icons.people_outline, size: 16),
                        label: Text('${recipe.servings} porciones'),
                      ),
                      Chip(
                        avatar: const Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: Colors.amber,
                        ),
                        label: Text('${recipe.rating}/5'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.8,
                    ),
                  ),
                  if (recipe.notes.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE6D7),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mis notas',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 5),
                          Text(recipe.notes),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  Text(
                    'Ingredientes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...ingredients.map(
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
                  Text(
                    'Preparación',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe.instructions,
                    style: const TextStyle(fontSize: 15.5, height: 1.65),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
