import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:task_tracket/models/task.dart';
import 'package:task_tracket/providers/task_provider.dart';
import 'package:task_tracket/screens/task_form_screen.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _searchController;
  late Subject<String> _searchSubject;
  String? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    
    _searchSubject = PublishSubject<String>();
    _searchSubject
        .debounceTime(const Duration(milliseconds: 300))
        .listen((query) {
          if (mounted) {
            Provider.of<TaskProvider>(context, listen: false).setSearchQuery(query);
          }
        });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchSubject.close();
    super.dispose();
  }

  List<Task> _getOngoingTasks(List<Task> tasks) {
    return tasks;
  }

  List<Task> _filterTasksByStatus(List<Task> tasks) {
    if (_selectedStatusFilter == null) {
      return tasks;
    }
    
    switch (_selectedStatusFilter) {
      case 'To-Do':
        return tasks.where((t) => t.status == TaskStatus.toDo).toList();
      case 'In Progress':
        return tasks.where((t) => t.status == TaskStatus.inProgress).toList();
      case 'Done':
        return tasks.where((t) => t.status == TaskStatus.done).toList();
      default:
        return tasks;
    }
  }

  List<Task> _filterTasksBySearch(List<Task> tasks) {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      return tasks;
    }
    return tasks.where((t) => t.title.toLowerCase().contains(query)).toList();
  }

  Widget _buildHighlightedTitle(String title, String searchQuery) {
    if (searchQuery.isEmpty) {
      return Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final query = searchQuery.toLowerCase();
    final lowerTitle = title.toLowerCase();
    final matches = <int>[];
    int startIndex = 0;

    while (true) {
      final index = lowerTitle.indexOf(query, startIndex);
      if (index == -1) break;
      matches.add(index);
      startIndex = index + query.length;
    }

    if (matches.isEmpty) {
      return Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final spans = <TextSpan>[];
    int lastIndex = 0;

    for (final matchIndex in matches) {
      if (matchIndex > lastIndex) {
        spans.add(
          TextSpan(
            text: title.substring(lastIndex, matchIndex),
            style: const TextStyle(color: Colors.white),
          ),
        );
      }

      spans.add(
        TextSpan(
          text: title.substring(matchIndex, matchIndex + query.length),
          style: const TextStyle(
            color: Color(0xFFFFD54F),
            fontWeight: FontWeight.bold,
            backgroundColor: Color(0xFF6C63FF),
          ),
        ),
      );

      lastIndex = matchIndex + query.length;
    }

    if (lastIndex < title.length) {
      spans.add(
        TextSpan(
          text: title.substring(lastIndex),
          style: const TextStyle(color: Colors.white),
        ),
      );
    }

    return RichText(
      text: TextSpan(
        children: spans,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  void _navigateToTask({Task? task}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(task: task),
      ),
    ).then((_) {
      if (mounted) {
        Provider.of<TaskProvider>(context, listen: false).fetchTasks();
      }
    });
  }

  void _deleteTask(BuildContext context, int taskId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  await Provider.of<TaskProvider>(context, listen: false)
                      .deleteTask(taskId);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Task deleted')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),

      body: Stack(
        children: [
          // MAIN CONTENT (goes under floating bar)
          Consumer<TaskProvider>(
            builder: (context, provider, _) {
              final statusFilteredTasks = _filterTasksByStatus(provider.tasks);
              final searchFilteredTasks = _filterTasksBySearch(statusFilteredTasks);
              final ongoingTasks = _getOngoingTasks(searchFilteredTasks);

              return Column(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Hello There 👋',
                                style: TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Manage Your Daily Task',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Filter
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: GestureDetector(
                            onTapDown: (details) {
                              _showFloatingDropdown(details.globalPosition);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFF3A3A3A)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _selectedStatusFilter ?? 'All Tasks',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  const Icon(Icons.expand_more_rounded, color: Colors.white70),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Your Tasks',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),

                  // TASK LIST
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ongoingTasks.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No tasks found",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ReorderableListView(
                                  onReorder: (oldIndex, newIndex) {
                                    Provider.of<TaskProvider>(context, listen: false)
                                        .reorderTasks(oldIndex, newIndex);
                                  },
                                  children: [
                                    ...ongoingTasks.map((task) {
                                      return Container(
                                        key: ValueKey(task.id),
                                        margin: const EdgeInsets.only(bottom: 12),
                                        child: _buildOngoingTaskCard(
                                          task,
                                          context,
                                          provider,
                                          _searchController.text,
                                        ),
                                      );
                                    }).toList(),

                                    // 👇 ADD THIS AT THE END
                                    const SizedBox(
                                      key: ValueKey('bottom-space'),
                                      height: 80,
                                    ),
                                  ],
                                  
                                ),
                    ),
                  ),
                ],
              );
            },
          ),

          // FLOATING BAR (TRUE OVERLAY)
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: _buildFloatingBar(),
          ),
        ],
      ),
    );
  }

  void _showFloatingDropdown(Offset position) async {
    final selected = await showMenu<String?>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      color: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      items: [
        _buildMenuItem('All Tasks', null),
        _buildMenuItem('To-Do', 'To-Do'),
        _buildMenuItem('In Progress', 'In Progress'),
        _buildMenuItem('Done', 'Done'),
      ],
    );

    if (selected != null || selected == null) {
      setState(() {
        _selectedStatusFilter = selected;
      });
    }
  }

  PopupMenuItem<String?> _buildMenuItem(String text, String? value) {
    final isSelected = _selectedStatusFilter == value;

    return PopupMenuItem<String?>(
      value: value,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(
              color: isSelected ? const Color(0xFF6C63FF) : Colors.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isSelected)
            const Icon(Icons.check, color: Color(0xFF6C63FF), size: 18),
        ],
      ),
    );
  }

  Widget _buildFloatingBar() {
  return Row(
    children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 55,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.white70),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (query) {
                        _searchSubject.add(query);
                      },
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Search tasks...",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      GestureDetector(
        onTap: () => _navigateToTask(),
        child: Container(
          height: 55,
          width: 55,
          decoration: BoxDecoration(
            color: const Color(0xFFFFD54F),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: const Icon(
            Icons.add,
            color: Color(0xFF1A1A1A),
            size: 28,
          ),
        ),
      ),
    ],
  );
}

  Widget _buildOngoingTaskCard(Task task, BuildContext context, TaskProvider provider, String searchQuery) {
    final progress = task.status == TaskStatus.done ? 100 : 
                     task.status == TaskStatus.inProgress ? 65 : 0;
    
    // Check if task is blocked
    final blockingTask = task.blockedById != null 
        ? provider.tasks.firstWhere(
            (t) => t.id == task.blockedById,
            orElse: () => task,
          )
        : null;
    
    final isBlocked = blockingTask != null && blockingTask.status != TaskStatus.done;
    
    // Get status display and color
    String statusText = '';
    Color statusColor = const Color(0xFF6C63FF);
    
    switch (task.status) {
      case TaskStatus.done:
        statusText = 'Done';
        statusColor = const Color(0xFF4CAF50);
        break;
      case TaskStatus.inProgress:
        statusText = 'In Progress';
        statusColor = const Color(0xFFFFA726);
        break;
      case TaskStatus.toDo:
        statusText = 'To-Do';
        statusColor = const Color(0xFF6C63FF);
        break;
    }
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Stack(
        children: [
          GestureDetector(
            onTap: isBlocked ? null : () => _navigateToTask(task: task),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isBlocked 
                    ? const Color(0xFF2A2A2A).withOpacity(0.5)
                    : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isBlocked 
                      ? const Color(0xFF3A3A3A).withOpacity(0.5)
                      : const Color(0xFF3A3A3A), 
                  width: 1,
                ),
              ),
              child: Opacity(
                opacity: isBlocked ? 0.6 : 1.0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _buildHighlightedTitle(task.title, searchQuery),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${progress.toInt()}%',
                          style: TextStyle(
                            fontSize: 14,
                            color: isBlocked ? Colors.grey.withOpacity(0.7) : Colors.grey,
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          height: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: progress / 100,
                              backgroundColor: const Color(0xFF3A3A3A),
                              valueColor: AlwaysStoppedAnimation(
                                progress == 100 ? const Color(0xFF4CAF50) : const Color(0xFFFFA726),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.access_time, 
                              size: 14, 
                              color: isBlocked ? Colors.grey.withOpacity(0.7) : Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              task.formatDueDate,
                              style: TextStyle(
                                fontSize: 12,
                                color: isBlocked ? Colors.grey.withOpacity(0.7) : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: isBlocked ? null : () => _navigateToTask(task: task),
                              child: Icon(
                                Icons.edit, 
                                size: 16, 
                                color: isBlocked 
                                    ? Colors.grey.withOpacity(0.5)
                                    : const Color(0xFF6C63FF),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => _deleteTask(context, task.id!),
                              child: const Icon(Icons.delete, size: 16, color: Colors.red),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Blocked overlay
          if (isBlocked)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withOpacity(0.4),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Blocked by: ${blockingTask.title}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
