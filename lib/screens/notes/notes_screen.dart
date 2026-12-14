
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const Color primary = Color(0xFF6C63C7);
  static const Color background = Color(0xFFF7F7FB);

  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final searchController = TextEditingController();

  String searchQuery = '';

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get notesCollection {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notes');
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> saveNote({
    required BuildContext dialogContext,
    String? documentId,
  }) async {
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter both title and note content'),
        ),
      );
      return;
    }

    final data = {
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (documentId == null) {
        await notesCollection.add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await notesCollection.doc(documentId).update(data);
      }

      if (!mounted) return;

      Navigator.pop(dialogContext);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            documentId == null
                ? 'Note saved successfully'
                : 'Note updated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save note')),
      );
    }
  }

  Future<void> openNoteDialog({
    DocumentSnapshot<Map<String, dynamic>>? note,
  }) async {
    titleController.text = note?.data()?['title'] ?? '';
    contentController.text = note?.data()?['content'] ?? '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            note == null ? 'Create Note' : 'Edit Note',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Note Title',
                      labelStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(
                        Icons.title,
                        size: 19,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contentController,
                    maxLines: 7,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Write your note...',
                      labelStyle: const TextStyle(fontSize: 12),
                      alignLabelWithHint: true,
                      prefixIcon: const Icon(
                        Icons.notes_outlined,
                        size: 19,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: primary,
              ),
              onPressed: () => saveNote(
                dialogContext: dialogContext,
                documentId: note?.id,
              ),
              child: Text(note == null ? 'Save Note' : 'Update Note'),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteNote(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        title: const Text(
          'Delete Note?',
          style: TextStyle(fontSize: 16),
        ),
        content: const Text(
          'Are you sure you want to delete this note?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await notesCollection.doc(id).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note deleted')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to delete note')),
      );
    }
  }

  Widget _searchField() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        setState(() {
          searchQuery = value.trim().toLowerCase();
        });
      },
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Search notes...',
        hintStyle: const TextStyle(fontSize: 12),
        prefixIcon: const Icon(Icons.search, size: 19),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  searchController.clear();
                  setState(() => searchQuery = '');
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEAE9F1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEAE9F1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primary),
        ),
      ),
    );
  }

  Widget _noteCard(
    DocumentSnapshot<Map<String, dynamic>> note,
    int index,
  ) {
    final data = note.data() ?? {};
    final title = data['title']?.toString() ?? '';
    final content = data['content']?.toString() ?? '';

    final colors = [
      const Color(0xFFF0EEFF),
      const Color(0xFFEAF5F1),
      const Color(0xFFFFF3E8),
      const Color(0xFFEAF2FC),
    ];

    final color = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFEAE9F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.note_alt_outlined,
                  color: primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF25243A),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Note options',
                iconSize: 19,
                onSelected: (value) {
                  if (value == 'edit') {
                    openNoteDialog(note: note);
                  } else if (value == 'delete') {
                    deleteNote(note.id);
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
          const SizedBox(height: 10),
          Text(
            content,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Color(0xFF656477),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState({required bool searchEmpty}) {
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
                Icons.note_alt_outlined,
                size: 40,
                color: primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              searchEmpty ? 'No Matching Notes' : 'No Notes Yet',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF25243A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              searchEmpty
                  ? 'Try searching with another keyword.'
                  : 'Create your first note to get started.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            if (!searchEmpty) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => openNoteDialog(),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                ),
                icon: const Icon(Icons.add, size: 17),
                label: const Text(
                  'Create Note',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Notes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF25243A),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openNoteDialog(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 18),
        label: const Text(
          'Create Note',
          style: TextStyle(fontSize: 12),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: notesCollection
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load notes'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          final allNotes = snapshot.data?.docs ?? [];

          final notes = allNotes.where((note) {
            final data = note.data();
            final title =
                data['title']?.toString().toLowerCase() ?? '';
            final content =
                data['content']?.toString().toLowerCase() ?? '';

            return title.contains(searchQuery) ||
                content.contains(searchQuery);
          }).toList();

          if (allNotes.isEmpty) {
            return _emptyState(searchEmpty: false);
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      10,
                    ),
                    child: _searchField(),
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
                          'My Saved Notes',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF25243A),
                          ),
                        ),
                        Text(
                          '${notes.length} notes',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: notes.isEmpty
                        ? _emptyState(searchEmpty: true)
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              90,
                            ),
                            itemCount: notes.length,
                            itemBuilder: (context, index) {
                              return _noteCard(notes[index], index);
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
