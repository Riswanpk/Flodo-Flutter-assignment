import 'package:flutter/foundation.dart';
import 'package:task_tracket/models/task.dart';
import 'package:task_tracket/services/api_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _allTasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _statusFilter = 'All';

  List<Task> get tasks => _filteredTasks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;

  Future<void> fetchTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allTasks = await ApiService.getTasks();
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTask(Task task) async {
    try {
      // Set order for new task (append to end)
      int nextOrder = _allTasks.isEmpty ? 0 : (_allTasks.fold<int>(0, (max, t) => t.order > max ? t.order : max) + 1);
      final taskWithOrder = task.copyWith(order: nextOrder);
      
      final newTask = await ApiService.createTask(taskWithOrder);
      _allTasks.add(newTask);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTask(int id, Task task) async {
    try {
      final updatedTask = await ApiService.updateTask(id, task);
      final index = _allTasks.indexWhere((t) => t.id == id);
      if (index >= 0) {
        _allTasks[index] = updatedTask;
      }

      // Handle recurring task: if marked as Done and is recurring, create next occurrence
      if (updatedTask.status == TaskStatus.done && 
          updatedTask.recurrence != TaskRecurrence.none) {
        await _createNextRecurrence(updatedTask);
      }

      _applyFilters();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _createNextRecurrence(Task completedTask) async {
    try {
      // Calculate next due date based on recurrence type
      DateTime nextDueDate;
      if (completedTask.recurrence == TaskRecurrence.daily) {
        nextDueDate = completedTask.dueDate.add(const Duration(days: 1));
      } else if (completedTask.recurrence == TaskRecurrence.weekly) {
        nextDueDate = completedTask.dueDate.add(const Duration(days: 7));
      } else {
        return; // No recurrence
      }

      // Create new task for next cycle
      final nextTask = Task(
        title: completedTask.title,
        description: completedTask.description,
        dueDate: nextDueDate,
        status: TaskStatus.toDo,
        blockedById: completedTask.blockedById,
        recurrence: completedTask.recurrence,
      );

      // Save to backend
      final createdTask = await ApiService.createTask(nextTask);
      _allTasks.insert(0, createdTask);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      print('Error creating next recurrence: $e');
      // Don't rethrow - allow the completed task update to succeed even if next recurrence fails
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await ApiService.deleteTask(id);
      _allTasks.removeWhere((t) => t.id == id);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    _applyFilters();
    notifyListeners();
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    // Work with a copy of all tasks to avoid modifying filtered list
    if (oldIndex >= _filteredTasks.length || newIndex >= _filteredTasks.length) return;

    // Get the task being moved from the filtered list
    final movedTask = _filteredTasks[oldIndex];

    // Remove from old position and insert at new position in filtered list
    _filteredTasks.removeAt(oldIndex);
    _filteredTasks.insert(newIndex, movedTask);

    // Recalculate order values for all visible tasks in the current filter
    // This preserves the reordering within the filtered view
    final updatedTasks = <Task>[];
    for (int i = 0; i < _filteredTasks.length; i++) {
      final task = _filteredTasks[i];
      final updatedTask = task.copyWith(order: i);
      updatedTasks.add(updatedTask);
      
      // Update in _allTasks as well
      final allTasksIndex = _allTasks.indexWhere((t) => t.id == task.id);
      if (allTasksIndex >= 0) {
        _allTasks[allTasksIndex] = updatedTask;
      }
    }

    notifyListeners();

    // Save reorder to backend - don't await to avoid blocking UI
    _saveReorderInBackground(updatedTasks);
  }

  Future<void> _saveReorderInBackground(List<Task> reorderedTasks) async {
    try {
      // Send batch update to backend
      for (final task in reorderedTasks) {
        if (task.id != null) {
          await ApiService.updateTask(task.id!, task);
        }
      }
      print('Task order saved successfully');
    } catch (e) {
      print('Error saving task order: $e');
      // Optionally fetch fresh list if save fails
      // await fetchTasks();
    }
  }

  void _applyFilters() {
    _filteredTasks = _allTasks.where((task) {
      final matchesSearch = _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'All' || task.statusString == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  bool isTaskBlocked(Task task) {
    if (task.blockedById == null) return false;
    final blockedTask = _allTasks.firstWhere(
      (t) => t.id == task.blockedById,
      orElse: () => Task(
        title: '',
        description: '',
        dueDate: DateTime.now(),
      ),
    );
    return blockedTask.status != TaskStatus.done;
  }

  List<Task> get availableBlockingTasks {
    return _allTasks
        .where((task) => task.id != null)
        .toList();
  }
}
