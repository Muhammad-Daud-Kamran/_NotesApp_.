import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data/local/db_helper.dart';
import 'app_theme.dart';

class NoteEditorPage extends StatefulWidget {
  final Map<String, dynamic>? note;

  const NoteEditorPage({super.key, this.note});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  DBHelper? dbRef;

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance;
    _titleController = TextEditingController(text: widget.note?[DBHelper.col_Note_title] ?? '');
    _descriptionController = TextEditingController(text: widget.note?[DBHelper.col_Note_description] ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty && description.isEmpty) {
      Navigator.pop(context);
      return;
    }

    if (title.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Title and Description cannot be empty',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (widget.note == null) {
      // Add new note
      await dbRef!.AddNote(mtitle: title, mdescription: description);
    } else {
      // Update existing note
      int noteId = widget.note![DBHelper.col_Note_S_no] as int;
      await dbRef!.UpdateNote(id: noteId, mtitle: title, mdescription: description);
    }
    
    if (mounted) {
      Navigator.pop(context, true); // Return true to indicate refresh needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => _saveNote(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: Theme.of(context).textTheme.displaySmall,
              decoration: InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintStyle: TextStyle(color: Theme.of(context).hintColor),
                filled: false,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TextField(
                controller: _descriptionController,
                style: Theme.of(context).textTheme.bodyLarge,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'Type something...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintStyle: TextStyle(color: Theme.of(context).hintColor),
                  filled: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
