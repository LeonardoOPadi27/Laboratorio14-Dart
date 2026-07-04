import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/saved_recipe.dart';

class RecipeEditorSheet extends StatefulWidget {
  const RecipeEditorSheet({super.key, this.meal, this.savedRecipe})
    : assert(meal != null || savedRecipe != null);

  final Meal? meal;
  final SavedRecipe? savedRecipe;

  @override
  State<RecipeEditorSheet> createState() => _RecipeEditorSheetState();
}

class _RecipeEditorSheetState extends State<RecipeEditorSheet> {
  late int _servings;
  late int _rating;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _servings = widget.savedRecipe?.servings ?? 2;
    _rating = widget.savedRecipe?.rating ?? 4;
    _notesController = TextEditingController(
      text: widget.savedRecipe?.notes ?? '',
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final previous = widget.savedRecipe;
    if (previous != null) {
      Navigator.pop(
        context,
        previous.copyWith(
          servings: _servings,
          rating: _rating,
          notes: _notesController.text.trim(),
        ),
      );
      return;
    }
    final meal = widget.meal!;
    Navigator.pop(
      context,
      SavedRecipe(
        apiId: meal.id,
        name: meal.name,
        category: meal.category,
        area: meal.area,
        imageUrl: meal.imageUrl,
        instructions: meal.instructions,
        ingredients: meal.ingredients.join('\n'),
        servings: _servings,
        rating: _rating,
        notes: _notesController.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.savedRecipe?.name ?? widget.meal!.name;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF9F6F1),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.savedRecipe == null ? 'Guardar receta' : 'Editar receta',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 22),
              const Text(
                'Porciones',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _servings > 1
                        ? () => setState(() => _servings--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 58,
                    child: Text(
                      '$_servings',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: _servings < 20
                        ? () => setState(() => _servings++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Mi valoración',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Row(
                children: List.generate(
                  5,
                  (index) => IconButton(
                    onPressed: () => setState(() => _rating = index + 1),
                    icon: Icon(
                      index < _rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: Colors.amber.shade700,
                      size: 31,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _notesController,
                minLines: 3,
                maxLines: 5,
                maxLength: 220,
                decoration: const InputDecoration(
                  labelText: 'Notas personales',
                  hintText: 'Ej. Agregar menos picante...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                child: Text(
                  widget.savedRecipe == null
                      ? 'Agregar a mi recetario'
                      : 'Guardar cambios',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
