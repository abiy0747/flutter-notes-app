import 'package:flutter/material.dart';
import '../models/note.dart';

class RecycleBinScreen extends StatelessWidget {
  final List<Note> notes;
  final VoidCallback onUpdate;

  const RecycleBinScreen({super.key, required this.notes, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    final deletedNotes = notes.where((note) => note.isDeleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recycle Bin"),
      ),
      body: deletedNotes.isEmpty
          ? const Center(child: Text("No deleted notes"))
          : ListView.builder(
        itemCount: deletedNotes.length,
        itemBuilder: (context, index) {
          final note = deletedNotes[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            child: ListTile(
              title: Text(note.title),
              subtitle: Text(note.content),
              trailing: IconButton(
                icon: const Icon(Icons.restore),
                onPressed: () {
                  // Restore the note in the main list
                  final originalIndex = notes.indexOf(note);
                  if (originalIndex != -1) {
                    notes[originalIndex].isDeleted = false;
                  }
                  onUpdate(); // refresh HomeScreen
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text("Note restored"),
                        duration: Duration(seconds: 4),
                      ),
                    );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}