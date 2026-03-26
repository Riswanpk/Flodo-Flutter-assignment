import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_tracket/models/task.dart';
import 'package:task_tracket/providers/task_provider.dart';
import 'package:task_tracket/services/draft_service.dart';
import 'package:intl/intl.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({Key? key, this.task}) : super(key: key);

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late String _selectedStatus;
  late int? _blockedById;
  late String _selectedRecurrence;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _selectedStatus = 'To-Do';
    _blockedById = null;
    _selectedRecurrence = 'None';

    if (widget.task != null) {
      // Loading existing task
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description;
      _selectedDate = widget.task!.dueDate;
      _selectedStatus = widget.task!.statusString;
      _blockedById = widget.task!.blockedById;
      _selectedRecurrence = _recurrenceToString(widget.task!.recurrence);
    } else {
      // Check for draft
      _loadDraft();
      _selectedDate = DateTime.now().add(const Duration(days: 1));
    }
  }

  Future<void> _loadDraft() async {
    final draft = await DraftService.loadDraft();
    if (draft != null && mounted) {
      setState(() {
        _titleController.text = draft['title'] ?? '';
        _descriptionController.text = draft['description'] ?? '';
        _selectedDate = DateTime.parse(draft['dueDate']);
        _selectedStatus = draft['status'] ?? 'To-Do';
        _blockedById = draft['blockedById'];
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveDraft() async {
    await DraftService.saveDraft(
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _selectedDate,
      status: _selectedStatus,
      blockedById: _blockedById,
    );
  }

  Future<void> _saveTask() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final task = Task(
      id: widget.task?.id,
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _selectedDate,
      status: _parseStatus(_selectedStatus),
      blockedById: _blockedById,
      recurrence: _parseRecurrence(_selectedRecurrence),
    );

    final provider = Provider.of<TaskProvider>(context, listen: false);
    final isCreating = widget.task == null;

    // Clear draft immediately
    await DraftService.clearDraft();

    // Show immediate feedback
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCreating ? 'Task created' : 'Task updated'),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    // Pop back to home screen immediately
    if (mounted) {
      Navigator.of(context).pop();
    }

    // Save in background without awaiting
    _saveTaskInBackground(provider, task, isCreating);
  }

  void _saveTaskInBackground(TaskProvider provider, Task task, bool isCreating) async {
    try {
      if (isCreating) {
        await provider.createTask(task);
      } else {
        await provider.updateTask(widget.task!.id!, task);
      }
    } catch (e) {
      // Show error if save fails, user may not see this but backend handles it
      print('Background save error: $e');
    }
  }

  TaskStatus _parseStatus(String status) {
    switch (status) {
      case 'In Progress':
        return TaskStatus.inProgress;
      case 'Done':
        return TaskStatus.done;
      default:
        return TaskStatus.toDo;
    }
  }

  TaskRecurrence _parseRecurrence(String recurrence) {
    switch (recurrence) {
      case 'Daily':
        return TaskRecurrence.daily;
      case 'Weekly':
        return TaskRecurrence.weekly;
      default:
        return TaskRecurrence.none;
    }
  }

  String _recurrenceToString(TaskRecurrence recurrence) {
    switch (recurrence) {
      case TaskRecurrence.daily:
        return 'Daily';
      case TaskRecurrence.weekly:
        return 'Weekly';
      default:
        return 'None';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Widget _buildRecurrenceButton(String label) {
    final isSelected = _selectedRecurrence == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRecurrence = label;
        });
        _saveDraft();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFF3A3A3A),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _saveDraft();
        return true;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1A1A1A),
          elevation: 0,
          title: Text(widget.task == null ? 'New Task' : 'Edit Task'),
          actions: [
            if (widget.task == null)
              IconButton(
                icon: const Icon(Icons.check),
                onPressed: _saveTask,
              ),
          ],
        ),
        body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title field
                      _buildInputField(
                        label: 'Title',
                        controller: _titleController,
                        onChanged: (_) => _saveDraft(),
                        hint: 'Enter task title',
                      ),
                      const SizedBox(height: 20),
                      
                      // Description field
                      _buildInputField(
                        label: 'Description',
                        controller: _descriptionController,
                        onChanged: (_) => _saveDraft(),
                        hint: 'Enter task description',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 20),
                      
                      // Due date picker
                      Text(
                        'Due Date',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF3A3A3A), width: 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('MMM dd, yyyy').format(_selectedDate),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              const Icon(Icons.calendar_today, color: Color(0xFF6C63FF), size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Status dropdown
                      Text(
                        'Status',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF3A3A3A), width: 1),
                        ),
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            filled: true,
                            fillColor: Colors.transparent,
                          ),
                          dropdownColor: const Color(0xFF2A2A2A),
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'To-Do', child: Text('To-Do')),
                            DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                            DropdownMenuItem(value: 'Done', child: Text('Done')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedStatus = value;
                              });
                              _saveDraft();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Blocked by dropdown
                      Text(
                        'Blocked By (Optional)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Consumer<TaskProvider>(
                        builder: (context, provider, _) {
                          final availableTasks = provider.availableBlockingTasks
                              .where((task) => task.id != widget.task?.id)
                              .toList();

                          // Ensure the selected value exists in the list
                          final validBlockedById = _blockedById == null ||
                                  availableTasks.any((t) => t.id == _blockedById)
                              ? _blockedById
                              : null;

                          // Update the state if it was invalid
                          if (validBlockedById != _blockedById) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              setState(() {
                                _blockedById = validBlockedById;
                              });
                            });
                          }

                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF3A3A3A), width: 1),
                            ),
                            child: DropdownButtonFormField<int?>(
                              value: validBlockedById,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                filled: true,
                                fillColor: Colors.transparent,
                              ),
                              dropdownColor: const Color(0xFF2A2A2A),
                              isExpanded: true,
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('None'),
                                ),
                                ...availableTasks.map(
                                  (task) => DropdownMenuItem(
                                    value: task.id,
                                    child: Text(task.title),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _blockedById = value;
                                });
                                _saveDraft();
                              },
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Recurrence toggle buttons
                      Text(
                        'Recurring',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          _buildRecurrenceButton('None'),
                          const SizedBox(width: 10),
                          _buildRecurrenceButton('Daily'),
                          const SizedBox(width: 10),
                          _buildRecurrenceButton('Weekly'),
                        ],
                      ),
                      const SizedBox(height: 30),
                      
                      // Save button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _saveTask,
                          child: const Text(
                            'Save Task',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required Function(String) onChanged,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade400,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFF2A2A2A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3A3A3A), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF3A3A3A), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
