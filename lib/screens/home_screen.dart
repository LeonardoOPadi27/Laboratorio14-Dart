import 'package:flutter/material.dart';

import '../data/peruvian_meals.dart';
import '../models/meal.dart';
import '../models/saved_recipe.dart';
import '../services/meal_api_service.dart';
import '../services/recipe_database.dart';
import 'meal_detail_screen.dart';
import 'recipe_editor_sheet.dart';
import 'saved_recipe_detail_screen.dart';
import '../widgets/recipe_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = MealApiService();
  final _searchController = TextEditingController();
  Future<List<Meal>>? _meals;
  List<SavedRecipe> _savedRecipes = const [];
  int _selectedIndex = 0;
  String _activeCategory = 'Para ti';

  static const _categories = [
    'Para ti',
    'Peruana',
    'Seafood',
    'Vegetarian',
    'Dessert',
  ];

  @override
  void initState() {
    super.initState();
    _meals = _api.searchMeals('chicken');
    _loadSavedRecipes();
  }

  @override
  void dispose() {
    _api.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedRecipes() async {
    try {
      final recipes = await RecipeDatabase.instance.readAll();
      if (mounted) setState(() => _savedRecipes = recipes);
    } catch (_) {
      if (mounted) setState(() => _savedRecipes = const []);
    }
  }

  void _search([String? value]) {
    FocusScope.of(context).unfocus();
    setState(() {
      _activeCategory = 'Para ti';
      _meals = _api.searchMeals(value ?? _searchController.text);
    });
  }

  void _selectCategory(String category) {
    setState(() {
      _activeCategory = category;
      _meals = switch (category) {
        'Para ti' => _api.searchMeals('chicken'),
        'Peruana' => Future.value(peruvianMeals),
        _ => _api.mealsByCategory(category),
      };
    });
  }

  Future<void> _saveMeal(Meal meal) async {
    final existing = _savedRecipes
        .where((item) => item.apiId == meal.id)
        .firstOrNull;
    if (existing != null) {
      _showMessage('Esta receta ya está en tu colección.');
      return;
    }
    final recipe = await showModalBottomSheet<SavedRecipe>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecipeEditorSheet(meal: meal),
    );
    if (recipe == null) return;
    await RecipeDatabase.instance.create(recipe);
    await _loadSavedRecipes();
    if (mounted) _showMessage('Receta guardada en tu colección.');
  }

  Future<bool> _editRecipe(SavedRecipe recipe) async {
    final updated = await showModalBottomSheet<SavedRecipe>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecipeEditorSheet(savedRecipe: recipe),
    );
    if (updated == null) return false;
    await RecipeDatabase.instance.update(updated);
    await _loadSavedRecipes();
    if (mounted) _showMessage('Cambios guardados.');
    return true;
  }

  Future<bool> _deleteRecipe(SavedRecipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar receta?'),
        content: Text('${recipe.name} saldrá de tu colección.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || recipe.id == null) return false;
    await RecipeDatabase.instance.delete(recipe.id!);
    await _loadSavedRecipes();
    if (mounted) _showMessage('Receta eliminada.');
    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [_buildDiscover(), _buildSavedRecipes()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Descubrir',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Mi recetario',
          ),
        ],
      ),
    );
  }

  Widget _buildDiscover() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SABORIA',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '¿Qué cocinamos hoy?',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE6D7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  color: Color(0xFFE86A33),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Busca pollo, pasta, curry...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                onPressed: _search,
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: category == _activeCategory,
                onSelected: (_) => _selectCategory(category),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
          child: Text(
            _activeCategory == 'Para ti'
                ? 'Inspiración para ti'
                : _activeCategory,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Meal>>(
            future: _meals,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) return _buildApiError();
              final meals = snapshot.data ?? const [];
              if (meals.isEmpty) return _buildEmptySearch();
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .73,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: meals.length,
                itemBuilder: (context, index) => _MealCard(
                  meal: meals[index],
                  onTap: () async {
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealDetailScreen(
                          meal: meals[index],
                          isSaved: _savedRecipes.any(
                            (r) => r.apiId == meals[index].id,
                          ),
                          onSave: () => _saveMeal(meals[index]),
                        ),
                      ),
                    );
                    _loadSavedRecipes();
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSavedRecipes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text(
            'Mi recetario',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '${_savedRecipes.length} ${_savedRecipes.length == 1 ? 'receta guardada' : 'recetas guardadas'}',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _savedRecipes.isEmpty
              ? _buildEmptyCollection()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: _savedRecipes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final recipe = _savedRecipes[index];
                    return _SavedRecipeCard(
                      recipe: recipe,
                      onTap: () async {
                        await Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SavedRecipeDetailScreen(
                              recipe: recipe,
                              onEdit: () => _editRecipe(recipe),
                              onDelete: () => _deleteRecipe(recipe),
                            ),
                          ),
                        );
                        _loadSavedRecipes();
                      },
                      onEdit: () {
                        _editRecipe(recipe);
                      },
                      onDelete: () {
                        _deleteRecipe(recipe);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildApiError() => _StateMessage(
    icon: Icons.wifi_off_rounded,
    title: 'Sin conexión con la cocina',
    message: 'Revisa tu internet e inténtalo nuevamente.',
    buttonLabel: 'Reintentar',
    onPressed: () => _search(_searchController.text),
  );

  Widget _buildEmptySearch() => const _StateMessage(
    icon: Icons.search_off_rounded,
    title: 'No encontramos recetas',
    message: 'Prueba buscando otro ingrediente o plato.',
  );

  Widget _buildEmptyCollection() => _StateMessage(
    icon: Icons.bookmark_add_outlined,
    title: 'Tu recetario está vacío',
    message: 'Explora recetas y guarda las que quieras preparar.',
    buttonLabel: 'Buscar recetas',
    onPressed: () => setState(() => _selectedIndex = 0),
  );
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.onTap});
  final Meal meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'meal-${meal.id}',
                child: SizedBox(
                  width: double.infinity,
                  child: RecipeImage(source: meal.imageUrl),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${meal.category} · ${meal.area}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedRecipeCard extends StatelessWidget {
  const _SavedRecipeCard({
    required this.recipe,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });
  final SavedRecipe recipe;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: RecipeImage(
                  source: recipe.imageUrl,
                  width: 92,
                  height: 92,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, size: 16),
                        Text(' ${recipe.servings}  '),
                        const Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: Colors.amber,
                        ),
                        Text(' ${recipe.rating}/5'),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      recipe.notes.isEmpty
                          ? 'Sin notas personales'
                          : recipe.notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });
  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE6D7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 34, color: const Color(0xFFE86A33)),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                if (buttonLabel != null) ...[
                  const SizedBox(height: 18),
                  FilledButton(onPressed: onPressed, child: Text(buttonLabel!)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
