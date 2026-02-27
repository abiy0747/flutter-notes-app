import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../models/note.dart';
import 'add_edit_note_screen.dart';
import 'recycle_bin_screen.dart'; // << Add this

class HomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const HomeScreen({super.key, required this.toggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  TextEditingController searchController = TextEditingController();
  String searchText = "";

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = notes.map((note) => jsonEncode(note.toJson())).toList();
    await prefs.setStringList('notes', notesJson);
  }

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getStringList('notes');

    if (notesJson != null) {
      setState(() {
        notes = notesJson.map((note) => Note.fromJson(jsonDecode(note))).toList();
      });
    }
  }

  void deleteNote(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {   // 👈 IMPORTANT
        return AlertDialog(
          title: const Text("Delete Note"),
          content: const Text("Are you sure you want to delete this note?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  notes[index].isDeleted = true;
                });
                saveNotes();

                Navigator.pop(dialogContext); // 👈 use dialogContext here

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content:
                      const Text('Note moved to Recycle Bin'),
                      duration: const Duration(seconds: 6),
                      action: SnackBarAction(
                        label: 'UNDO',
                        onPressed: () {
                          setState(() {
                            notes[index].isDeleted = false;
                          });
                          saveNotes();
                        },
                      ),
                    ),
                  );
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    // Filter non-deleted notes
    List<Note> filteredNotes = notes
        .where((note) => !note.isDeleted && note.title.toLowerCase().contains(searchText.toLowerCase()))
        .toList();

    // Sort favorites first, then newest
    filteredNotes.sort((a, b) {
      if (a.isFavorite && !b.isFavorite) return -1;
      if (!a.isFavorite && b.isFavorite) return 1;
      return b.date.compareTo(a.date);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text("Abiy Notes"),
        actions: [
          // Recycle Bin button
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecycleBinScreen(
                    notes: notes,
                    onUpdate: () => setState(() {}), // refresh after restore
                  ),
                ),
              );
            },
          ),
          // Dark mode toggle
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search notes...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),
        ),
      ),
      body: filteredNotes.isEmpty
          ? const Center(child: Text("No notes yet. Click + to add one."))
          : ListView.builder(
        itemCount: filteredNotes.length,
        itemBuilder: (context, index) {
          final note = filteredNotes[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            child: ListTile(
              title: Text(note.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.content),
                  Text(
                    note.date,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Heart icon for favorite
                  IconButton(
                    icon: Icon(
                      note.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: note.isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        note.isFavorite = !note.isFavorite;
                      });
                      saveNotes();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => deleteNote(notes.indexOf(note)),
                  ),
                ],
              ),

              onTap: () async {
                final editedNote = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditNoteScreen(note: note)),
                );
                if (editedNote != null) {
                  setState(() {
                    final idx = notes.indexOf(note);
                    notes[idx] = editedNote;
                  });
                  saveNotes();
                }
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newNote = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditNoteScreen()),
          );
          if (newNote != null) {
            setState(() {
              notes.add(newNote);
            });
            saveNotes();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}