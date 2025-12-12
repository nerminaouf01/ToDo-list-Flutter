import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme_extension.dart'; // 👈 IMPORT DU THEME

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo List Pro',
      debugShowCheckedModeBanner: false,

      // -------------------------------
      //       🌟 NOUVEAU THEME 🌟
      // -------------------------------
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        extensions: const [
          AppThemeExtension(
            accentColor: Colors.deepPurple,
          ),
        ],
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData.dark().textTheme,
        ),
        cardTheme:  CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        extensions: const [
          AppThemeExtension(
            accentColor: Colors.deepPurpleAccent,
          ),
        ],
      ),

      themeMode: _themeMode,
      home: TodoListPage(onThemeToggle: _toggleTheme, themeMode: _themeMode),
    );
  }
}

class TodoListPage extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;

  const TodoListPage({
    super.key,
    required this.onThemeToggle,
    required this.themeMode,
  });

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage>
    with SingleTickerProviderStateMixin {
  final List<TodoItem> _todos = [];
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _filterOption = 'Toutes';
  String _searchQuery = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = prefs.getString('todos');
    if (todosJson != null) {
      final List<dynamic> decoded = jsonDecode(todosJson);
      setState(() {
        _todos.addAll(
            decoded.map((item) => TodoItem.fromJson(item)).toList());
      });
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson =
    jsonEncode(_todos.map((todo) => todo.toJson()).toList());
    await prefs.setString('todos', todosJson);
  }

  void _addTodo() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        _todos.insert(
          0,
          TodoItem(
            title: _controller.text,
            createdAt: DateTime.now(),
          ),
        );
        _controller.clear();
      });
      _saveTodos();
      _showSnackBar('Tâche ajoutée ✓', Icons.check_circle);
      _animationController.forward().then((_) => _animationController.reverse());
    }
  }

  void _addTodoWithDetails() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime? selectedDate;
    String selectedCategory = 'Personnel';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nouvelle tâche'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Titre*',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: [
                    'Personnel',
                    'Travail',
                    'Courses',
                    'Santé',
                    'Autre'
                  ]
                      .map((cat) =>
                      DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate:
                      DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() {
                        selectedDate = date;
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    selectedDate != null
                        ? 'Échéance: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                        : 'Ajouter une échéance',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    _todos.insert(
                      0,
                      TodoItem(
                        title: titleController.text,
                        description: descController.text,
                        category: selectedCategory,
                        dueDate: selectedDate,
                        createdAt: DateTime.now(),
                      ),
                    );
                  });
                  _saveTodos();
                  Navigator.pop(context);
                  _showSnackBar('Tâche créée ✓', Icons.check_circle);
                }
              },
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleTodo(int index) {
    setState(() {
      _todos[index].isDone = !_todos[index].isDone;
      if (_todos[index].isDone) {
        _todos[index].completedAt = DateTime.now();
      } else {
        _todos[index].completedAt = null;
      }
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    final todo = _todos[index];
    setState(() {
      _todos.removeAt(index);
    });
    _saveTodos();
    _showSnackBar(
      'Tâche supprimée',
      Icons.delete,
      action: SnackBarAction(
        label: 'Annuler',
        onPressed: () {
          setState(() {
            _todos.insert(index, todo);
          });
          _saveTodos();
        },
      ),
    );
  }

  void _editTodo(int index) {
    final titleController =
    TextEditingController(text: _todos[index].title);
    final descController =
    TextEditingController(text: _todos[index].description);
    String selectedCategory = _todos[index].category;
    DateTime? selectedDate = _todos[index].dueDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Modifier la tâche'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Titre',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    'Personnel',
                    'Travail',
                    'Courses',
                    'Santé',
                    'Autre'
                  ]
                      .map((cat) =>
                      DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate:
                      DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() {
                        selectedDate = date;
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    selectedDate != null
                        ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                        : 'Ajouter échéance',
                  ),
                ),
                if (selectedDate != null)
                  TextButton.icon(
                    onPressed: () {
                      setDialogState(() {
                        selectedDate = null;
                      });
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('Retirer échéance'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    _todos[index].title = titleController.text;
                    _todos[index].description = descController.text;
                    _todos[index].category = selectedCategory;
                    _todos[index].dueDate = selectedDate;
                  });
                  _saveTodos();
                  Navigator.pop(context);
                  _showSnackBar('Tâche modifiée ✓', Icons.check_circle);
                }
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  void _togglePriority(int index) {
    setState(() {
      _todos[index].isPriority = !_todos[index].isPriority;
    });
    _saveTodos();
  }

  void _clearCompleted() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text('Supprimer toutes les tâches terminées ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _todos.removeWhere((todo) => todo.isDone);
              });
              _saveTodos();
              Navigator.pop(context);
              _showSnackBar('Tâches nettoyées ✓', Icons.cleaning_services);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showStatistics() {
    final completed = _todos.where((t) => t.isDone).length;
    final active = _todos.length - completed;
    final priority =
        _todos.where((t) => t.isPriority && !t.isDone).length;
    final overdue = _todos
        .where((t) =>
    !t.isDone &&
        t.dueDate != null &&
        t.dueDate!.isBefore(DateTime.now()))
        .length;

    final categories = <String, int>{};
    for (var todo in _todos) {
      categories[todo.category] = (categories[todo.category] ?? 0) + 1;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.analytics),
            SizedBox(width: 8),
            Text('Statistiques'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _buildStatRow('Total des tâches', _todos.length, Icons.list),
              _buildStatRow('Actives', active, Icons.pending_actions),
              _buildStatRow('Terminées', completed, Icons.check_circle),
              _buildStatRow('Prioritaires', priority, Icons.star),
              _buildStatRow('En retard', overdue, Icons.warning,
                  color: Colors.red),
              const Divider(height: 24),
              const Text('Par catégorie:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...categories.entries
                  .map((entry) => Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key),
                    Chip(label: Text('${entry.value}')),
                  ],
                ),
              ))
              ,
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, int value, IconData icon,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  List<TodoItem> _getFilteredTodos() {
    var filtered = _todos.where((todo) {
      if (_searchQuery.isNotEmpty) {
        return todo.title
            .toLowerCase()
            .contains(_searchQuery.toLowerCase()) ||
            todo.description
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());
      }
      return true;
    }).toList();

    switch (_filterOption) {
      case 'Actives':
        return filtered.where((todo) => !todo.isDone).toList();
      case 'Terminées':
        return filtered.where((todo) => todo.isDone).toList();
      case 'Prioritaires':
        return filtered
            .where((todo) => todo.isPriority && !todo.isDone)
            .toList();
      case 'En retard':
        return filtered
            .where((todo) =>
        !todo.isDone &&
            todo.dueDate != null &&
            todo.dueDate!.isBefore(DateTime.now()))
            .toList();
      default:
        return filtered;
    }
  }

  void _showSnackBar(String message, IconData icon,
      {SnackBarAction? action}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        duration: const Duration(seconds: 2),
        action: action,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🔥 Accent color dynamique
    final accent =
        Theme.of(context).extension<AppThemeExtension>()!.accentColor;

    final filteredTodos = _getFilteredTodos();
    final completedCount = _todos.where((t) => t.isDone).length;
    final activeCount = _todos.length - completedCount;
    final overdueCount = _todos
        .where((t) =>
    !t.isDone &&
        t.dueDate != null &&
        t.dueDate!.isBefore(DateTime.now()))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List Pro'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(widget.themeMode == ThemeMode.light
                ? Icons.dark_mode
                : Icons.light_mode),
            onPressed: widget.onThemeToggle,
            tooltip: 'Changer le thème',
          ),
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: _showStatistics,
            tooltip: 'Statistiques',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'clear') {
                _clearCompleted();
              }
            },
            itemBuilder: (context) =>
            [
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, size: 20),
                    SizedBox(width: 8),
                    Text('Effacer terminées'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // --------------------------------------------------------
          //     ⭐ BARRE DE STATISTIQUES RAPIDES (Style Material 3)
          // --------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildQuickStatCard(
                    'Total', _todos.length, Icons.list),
                _buildQuickStatCard(
                    'Actives', activeCount, Icons.pending_actions),
                _buildQuickStatCard(
                    'Terminées', completedCount, Icons.check_circle),
                if (overdueCount > 0)
                  _buildQuickStatCard('Retard', overdueCount,
                      Icons.warning,
                      color: Colors.red),
              ],
            ),
          ),

          // 🔍 RECHERCHE
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // FILTRES
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                'Toutes',
                'Actives',
                'Terminées',
                'Prioritaires',
                'En retard'
              ].map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: _filterOption == filter,
                    onSelected: (selected) {
                      setState(() {
                        _filterOption = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // --------------------------------------------------------
          //               📌 LISTE DES TÂCHES
          // --------------------------------------------------------
          Expanded(
            child: filteredTodos.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.8,
                      end: 1.0,
                    ).animate(
                      CurvedAnimation(
                        parent:
                        _animationController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: Icon(
                      _searchQuery.isNotEmpty
                          ? Icons.search_off
                          : Icons.inbox,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _searchQuery.isNotEmpty
                        ? 'Aucun résultat'
                        : 'Aucune tâche',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _searchQuery.isNotEmpty
                        ? 'Essayez une autre recherche'
                        : 'Appuyez sur + pour ajouter',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding:
              const EdgeInsets.only(bottom: 80),
              itemCount: filteredTodos.length,
              itemBuilder: (context, index) {
                final todoIndex =
                _todos.indexOf(filteredTodos[index]);
                final todo = filteredTodos[index];
                final isOverdue = todo.dueDate != null &&
                    !todo.isDone &&
                    todo.dueDate!
                        .isBefore(DateTime.now());

                return Dismissible(
                  key: Key(todo.createdAt.toString()),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete,
                        color: Colors.white),
                  ),
                  direction:
                  DismissDirection.endToStart,
                  onDismissed: (_) =>
                      _deleteTodo(todoIndex),
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    elevation: todo.isPriority ? 3 : 1,
                    color: isOverdue
                        ? Colors.red[50]
                        : (todo.isPriority
                        ? Colors.amber[50]
                        : null),
                    child: ExpansionTile(
                      leading: Checkbox(
                        value: todo.isDone,
                        onChanged: (_) =>
                            _toggleTodo(todoIndex),
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          decoration: todo.isDone
                              ? TextDecoration
                              .lineThrough
                              : null,
                          color: todo.isDone
                              ? Colors.grey
                              : null,
                          fontWeight: todo.isPriority
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Chip(
                                label: Text(
                                  todo.category,
                                  style: const TextStyle(
                                      fontSize: 10),
                                ),
                                padding:
                                EdgeInsets.zero,
                                materialTapTargetSize:
                                MaterialTapTargetSize
                                    .shrinkWrap,
                              ),
                              const SizedBox(
                                  width: 8),
                              Text(
                                _formatDate(
                                    todo.createdAt),
                                style: const TextStyle(
                                    fontSize: 11),
                              ),
                            ],
                          ),
                          if (todo.dueDate != null)
                            Row(
                              children: [
                                Icon(
                                  Icons
                                      .calendar_today,
                                  size: 12,
                                  color: isOverdue
                                      ? Colors.red
                                      : Colors.blue,
                                ),
                                const SizedBox(
                                    width: 4),
                                Text(
                                  'Échéance: ${todo.dueDate!.day}/${todo.dueDate!.month}/${todo.dueDate!.year}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isOverdue
                                        ? Colors.red
                                        : Colors.blue,
                                    fontWeight: isOverdue
                                        ? FontWeight
                                        .bold
                                        : FontWeight
                                        .normal,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize:
                        MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              todo.isPriority
                                  ? Icons.star
                                  : Icons
                                  .star_border,
                              color: todo.isPriority
                                  ? Colors.amber
                                  : null,
                            ),
                            onPressed: () =>
                                _togglePriority(
                                    todoIndex),
                          ),
                          IconButton(
                            icon: const Icon(
                                Icons.edit, size: 20),
                            onPressed: () =>
                                _editTodo(todoIndex),
                          ),
                        ],
                      ),
                      children: [
                        if (todo.description
                            .isNotEmpty)
                          Padding(
                            padding:
                            const EdgeInsets.all(
                                16),
                            child: Align(
                              alignment: Alignment
                                  .centerLeft,
                              child: Text(
                                todo.description,
                                style:
                                const TextStyle(
                                    fontSize: 14),
                              ),
                            ),
                          ),
                        if (todo.completedAt != null)
                          Padding(
                            padding: const EdgeInsets
                                .symmetric(
                                horizontal: 16,
                                vertical: 8),
                            child: Text(
                              'Terminée le ${_formatDate(todo.completedAt!)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontStyle:
                                  FontStyle.italic),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // ---------------------------------------------------------
      //           ⭐ FloatingAction Buttons avec Accent Color
      // ---------------------------------------------------------
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'add_detailed',
            backgroundColor: accent,
            onPressed: _addTodoWithDetails,
            child: const Icon(Icons.add_task),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.small(
            heroTag: 'add_simple',
            backgroundColor: accent,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Ajout rapide'),
                  content: TextField(
                    controller: _controller,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Titre de la tâche...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) {
                      _addTodo();
                      Navigator.pop(context);
                    },
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        _addTodo();
                        Navigator.pop(context);
                      },
                      child: const Text('Ajouter'),
                    ),
                  ],
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatCard(
      String label, int count, IconData icon,
      {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todoDate = DateTime(date.year, date.month, date.day);

    if (todoDate == today) {
      return "Aujourd'hui ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    } else if (todoDate ==
        today.subtract(const Duration(days: 1))) {
      return 'Hier ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}

class TodoItem {
  String title;
  String description;
  bool isDone;
  bool isPriority;
  String category;
  DateTime createdAt;
  DateTime? completedAt;
  DateTime? dueDate;

  TodoItem({
    required this.title,
    this.description = '',
    this.isDone = false,
    this.isPriority = false,
    this.category = 'Personnel',
    required this.createdAt,
    this.completedAt,
    this.dueDate,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'isDone': isDone,
    'isPriority': isPriority,
    'category': category,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) =>
      TodoItem(
        title: json['title'],
        description: json['description'] ?? '',
        isDone: json['isDone'] ?? false,
        isPriority: json['isPriority'] ?? false,
        category: json['category'] ?? 'Personnel',
        createdAt: DateTime.parse(json['createdAt']),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'])
            : null,
        dueDate: json['dueDate'] != null
            ? DateTime.parse(json['dueDate'])
            : null,
      );
}
