
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CalendarTasksScreen extends StatefulWidget {
  const CalendarTasksScreen({super.key});

  @override
  State<CalendarTasksScreen> createState() =>
      _CalendarTasksScreenState();
}

class _CalendarTasksScreenState extends State<CalendarTasksScreen> {
  static const Color primary = Color(0xFF6C63C7);
  static const Color background = Color(0xFFF7F7FB);

  final user = FirebaseAuth.instance.currentUser;

  CollectionReference<Map<String, dynamic>> get tasksCollection {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('tasks');
  }

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String selectedPriority = 'Medium';
  DateTime selectedDate = DateTime.now();

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Color priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFD94B55);
      case 'Low':
        return const Color(0xFF269B68);
      default:
        return const Color(0xFFD58A25);
    }
  }

  Future<void> saveTask({
    required BuildContext dialogContext,
    String? documentId,
  }) async {
    if (!formKey.currentState!.validate()) return;

    final data = {
      'title': titleController.text.trim(),
      'description': descriptionController.text.trim(),
      'priority': selectedPriority,
      'dueDate': Timestamp.fromDate(selectedDate),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (documentId == null) {
        await tasksCollection.add({
          ...data,
          'completed': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await tasksCollection.doc(documentId).update(data);
      }

      if (!mounted) return;

      Navigator.pop(dialogContext);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            documentId == null
                ? 'Task added successfully'
                : 'Task updated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save task: $e')),
      );
    }
  }

  Future<void> openTaskDialog({
    DocumentSnapshot<Map<String, dynamic>>? task,
  }) async {
    titleController.text = task?.data()?['title'] ?? '';
    descriptionController.text =
        task?.data()?['description'] ?? '';
    selectedPriority = task?.data()?['priority'] ?? 'Medium';

    final existingDate = task?.data()?['dueDate'];
    selectedDate = existingDate is Timestamp
        ? existingDate.toDate()
        : DateTime.now();

    formKey.currentState?.reset();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(
                task == null ? 'Add Task' : 'Edit Task',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SizedBox(
                width: 390,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: titleController,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            labelText: 'Task Title',
                            labelStyle:
                                const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(
                              Icons.task_alt,
                              size: 19,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(9),
                            ),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Enter task title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 11),
                        TextFormField(
                          controller: descriptionController,
                          maxLines: 3,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            labelText: 'Description',
                            labelStyle:
                                const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(
                              Icons.notes_outlined,
                              size: 19,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(9),
                            ),
                          ),
                        ),
                        const SizedBox(height: 11),
                        DropdownButtonFormField<String>(
                          initialValue: selectedPriority,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Priority',
                            labelStyle:
                                const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(
                              Icons.flag_outlined,
                              size: 19,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(9),
                            ),
                          ),
                          items: ['Low', 'Medium', 'High']
                              .map(
                                (priority) => DropdownMenuItem(
                                  value: priority,
                                  child: Text(
                                    priority,
                                    style: const TextStyle(
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              dialogSetState(() {
                                selectedPriority = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 11),
                        Container(
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: ListTile(
                            dense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                            leading: const Icon(
                              Icons.calendar_month_outlined,
                              color: primary,
                              size: 20,
                            ),
                            title: const Text(
                              'Due Date',
                              style: TextStyle(fontSize: 12),
                            ),
                            subtitle: Text(
                              formatDate(selectedDate),
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: const Icon(
                              Icons.edit_calendar_outlined,
                              size: 18,
                            ),
                            onTap: () async {
                              final date = await showDatePicker(
                                context: dialogContext,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );

                              if (date != null) {
                                dialogSetState(() {
                                  selectedDate = date;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                  ),
                  onPressed: () => saveTask(
                    dialogContext: dialogContext,
                    documentId: task?.id,
                  ),
                  child: Text(
                    task == null ? 'Save Task' : 'Update Task',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> toggleTask(
    DocumentSnapshot<Map<String, dynamic>> task,
    bool completed,
  ) async {
    try {
      await tasksCollection.doc(task.id).update({
        'completed': completed,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update task: $e')),
      );
    }
  }

  Future<void> deleteTask(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        title: const Text(
          'Delete Task?',
          style: TextStyle(fontSize: 16),
        ),
        content: const Text(
          'Are you sure you want to delete this task?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await tasksCollection.doc(id).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete task: $e')),
      );
    }
  }

  Widget _summaryCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: const Color(0xFFEAE9F1)),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 17, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF25243A),
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskCard(
    DocumentSnapshot<Map<String, dynamic>> task,
  ) {
    final data = task.data() ?? {};
    final completed = data['completed'] == true;
    final title = data['title']?.toString() ?? '';
    final description =
        data['description']?.toString() ?? '';
    final priority = data['priority']?.toString() ?? 'Medium';

    final dateValue = data['dueDate'];
    final date = dateValue is Timestamp
        ? dateValue.toDate()
        : DateTime.now();

    final color = priorityColor(priority);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: completed
              ? const Color(0xFFD7EBDD)
              : const Color(0xFFEAE9F1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 21,
            height: 21,
            child: Checkbox(
              value: completed,
              activeColor: Colors.green,
              onChanged: (value) {
                if (value != null) {
                  toggleTask(task, value);
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF25243A),
                    decoration: completed
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: Colors.black54,
                    ),
                  ),
                ],
                const SizedBox(height: 9),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    _infoChip(
                      Icons.calendar_today_outlined,
                      formatDate(date),
                      const Color(0xFF6C63C7),
                    ),
                    _infoChip(
                      Icons.flag_outlined,
                      priority,
                      color,
                    ),
                    if (completed)
                      _infoChip(
                        Icons.check_circle_outline,
                        'Completed',
                        Colors.green,
                      ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Task options',
            iconSize: 19,
            onSelected: (value) {
              if (value == 'edit') {
                openTaskDialog(task: task);
              } else if (value == 'delete') {
                deleteTask(task.id);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 17),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 17,
                      color: Colors.red,
                    ),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(
    IconData icon,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EEFF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.event_note_outlined,
                size: 40,
                color: primary,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No Tasks Yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF25243A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Create your first task and organize your day.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => openTaskDialog(),
              style: FilledButton.styleFrom(
                backgroundColor: primary,
              ),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'Add Task',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Calendar & Tasks',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openTaskDialog(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 18),
        label: const Text(
          'Add Task',
          style: TextStyle(fontSize: 12),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: tasksCollection.orderBy('dueDate').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load tasks. Please try again.',
                style: TextStyle(fontSize: 12),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          final tasks = snapshot.data?.docs ?? [];

          if (tasks.isEmpty) return _emptyState();

          final completedCount = tasks
              .where((task) => task.data()['completed'] == true)
              .length;

          final pendingCount = tasks.length - completedCount;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      12,
                    ),
                    child: Row(
                      children: [
                        _summaryCard(
                          title: 'Total Tasks',
                          count: tasks.length,
                          icon: Icons.list_alt,
                          color: primary,
                        ),
                        const SizedBox(width: 9),
                        _summaryCard(
                          title: 'Pending',
                          count: pendingCount,
                          icon: Icons.pending_actions,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 9),
                        _summaryCard(
                          title: 'Completed',
                          count: completedCount,
                          icon: Icons.task_alt,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'My Tasks',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF25243A),
                          ),
                        ),
                        Text(
                          '${tasks.length} items',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        90,
                      ),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        return _taskCard(tasks[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
