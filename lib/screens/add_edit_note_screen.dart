import 'package:flutter/material.dart';
import '../models/note.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note; // existing note (if editing)
  final int? index; // optional index of note in list

  const AddEditNoteScreen({super.key, this.note, this.index});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  // Controllers for text fields
  TextEditingController titleController = TextEditingController();
  TextEditingController contentController = TextEditingController();

  // Class-level variables for category and color
  String selectedCategory = 'Personal';
  Color selectedColor = Colors.white;

  @override
  void initState() {
    super.initState();

    // If editing an existing note, fill the fields
    if (widget.note != null) {
      titleController.text = widget.note!.title;
      contentController.text = widget.note!.content;
      selectedCategory = widget.note!.category; // existing category
      selectedColor = Color(widget.note!.colorValue); // existing color
    }
  }


    void saveNote() {
      final newNote = Note(
        title: titleController.text,
        content: contentController.text,
        category: selectedCategory,
        date: DateTime.now().toString(),
        // FIXED LINE BELOW:
        colorValue: selectedColor.toARGB32(),
      );

      Navigator.pop(context, newNote);
    }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note != null ? 'Edit Note' : 'Add Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(
                labelText: 'Content',
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 10),
            // Category dropdown
            DropdownButtonFormField<String>(
              initialValue: selectedCategory, // use initialValue
              items: ['Personal', 'Work', 'Ideas', 'Other']
                  .map((cat) => DropdownMenuItem(
                value: cat,
                child: Text(cat),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
              decoration: InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Color picker
            Row(
              children: [
                const Text('Note Color: '),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () async {
                    // simple color selection
                    Color? picked = await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Pick a color'),
                        content: Wrap(
                          spacing: 10,
                          children: [
                            colorCircle(Colors.white),
                            colorCircle(Colors.yellow),
                            colorCircle(Colors.green),
                            colorCircle(Colors.blue),
                            colorCircle(Colors.red),
                          ],
                        ),
                      ),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedColor = picked;
                      });
                    }
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    color: selectedColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // helper widget for color selection
  Widget colorCircle(Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context, color);
      },
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black),
        ),
      ),
    );
  }
}