import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/task_tile.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});
  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  int _currentIndex = 0;
  String _filterCat = 'All';
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);
    final search = ref.watch(searchQueryProvider);
    final allTasks = ref.watch(taskProvider).reversed.toList();

    // incompleate compleate
    final incomplete = allTasks.where((t) => !t.isCompleted).toList();
    final completed = allTasks.where((t) => t.isCompleted).toList();

    final currentList = _currentIndex == 0 ? incomplete : completed;

    // search and filter
    final filtered = currentList.where((t) {
      final matchCat = _filterCat == 'All' || t.category == _filterCat;
      final matchSearch = t.title.toLowerCase().contains(search.toLowerCase());
      return matchCat && matchSearch;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _currentIndex == 0 ? 'EasyTask 🚀' : 'Completed ✅',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // theme switch button
                  IconButton(
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: Colors.amber,
                    ),
                    onPressed: () =>
                        ref.read(themeProvider.notifier).toggleTheme(),
                  ),
                ],
              ),
              Text(
                _currentIndex == 0
                    ? '${incomplete.length} pending tasks'
                    : '${completed.length} tasks finished',
                style: const TextStyle(color: Colors.white38),
              ),
              const SizedBox(height: 15),

              // search button
              TextField(
                controller: _searchController,
                onChanged: (v) =>
                    ref.read(searchQueryProvider.notifier).state = v,
                decoration: InputDecoration(
                  hintText: _currentIndex == 0
                      ? 'Search pending tasks...'
                      : 'Search completed tasks...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // cattagory filter
              _toChipsContainer(isDark),
              const SizedBox(height: 15),

              // main track list area
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          _currentIndex == 0
                              ? 'No pending tasks found!'
                              : 'No completed tasks yet!',
                          style: const TextStyle(color: Colors.white38),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, idx) {
                          final task = filtered[idx];
                          return GestureDetector(
                            onTap: () =>
                                _openBottomSheet(context, existingTask: task),
                            child: TaskTile(
                              key: ValueKey(task.id),
                              task: task,
                              onToggle: () => ref
                                  .read(taskProvider.notifier)
                                  .toggleTaskStatus(task),
                              onDelete: () => ref
                                  .read(taskProvider.notifier)
                                  .deleteTask(task.id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.deepPurpleAccent,
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () => _openBottomSheet(context),
            )
          : null,

      // Bottom Navigation Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(
              Icons.assignment_rounded,
              color: Colors.deepPurpleAccent,
            ),
            label: 'Pending',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(
              Icons.task_alt_rounded,
              color: Colors.greenAccent,
            ),
            label: 'Completed',
          ),
        ],
      ),
    );
  }

  // catagory widget helper
  Widget _toChipsContainer(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ['All', 'Work', 'Personal', 'Shopping']
            .map(
              (cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _filterCat == cat,
                  onSelected: (_) => setState(() => _filterCat = cat),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // task add
  void _openBottomSheet(BuildContext context, {TaskModel? existingTask}) {
    final titleCtrl = TextEditingController(text: existingTask?.title);
    final descCtrl = TextEditingController(text: existingTask?.description);
    DateTime selectedDate =
        existingTask?.dueDate ?? DateTime.now().add(const Duration(minutes: 2));
    String cat = existingTask?.category ?? 'Work';
    final isEdit = existingTask != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              top: 20,
              left: 20,
              right: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEdit ? 'Edit Task' : 'New Task',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(hintText: 'Title'),
                ),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(hintText: 'Description'),
                ),
                ListTile(
                  title: const Text('Date & Time'),
                  trailing: Text(
                    DateFormat('MMM dd, hh:mm a').format(selectedDate),
                  ),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (d != null) {
                      if (!ctx.mounted) return;
                      final t = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selectedDate),
                      );
                      if (t != null && ctx.mounted) {
                        setModalState(
                          () => selectedDate = DateTime(
                            d.year,
                            d.month,
                            d.day,
                            t.hour,
                            t.minute,
                          ),
                        );
                      }
                    }
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['Work', 'Personal', 'Shopping']
                      .map(
                        (c) => ChoiceChip(
                          label: Text(c),
                          selected: cat == c,
                          onSelected: (_) => setModalState(() => cat = c),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  onPressed: () {
                    if (titleCtrl.text.isEmpty) return;
                    if (isEdit) {
                      existingTask.title = titleCtrl.text;
                      existingTask.description = descCtrl.text;
                      existingTask.dueDate = selectedDate;
                      existingTask.category = cat;
                      ref.read(taskProvider.notifier).updateTask(existingTask);
                    } else {
                      ref
                          .read(taskProvider.notifier)
                          .addTask(
                            TaskModel(
                              id: const Uuid().v4(),
                              title: titleCtrl.text,
                              description: descCtrl.text,
                              dueDate: selectedDate,
                              category: cat,
                            ),
                          );
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    isEdit ? 'Save' : 'Add',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
