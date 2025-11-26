import 'package:flutter/material.dart';
import 'package:appwrite/models.dart';
import '../services/note_service.dart';

class AddNoteModal extends StatefulWidget {
  final Function(Document) onNoteAdded;
  final String userId;
  const AddNoteModal({super.key, required this.onNoteAdded, required this.userId});

  @override
  State<AddNoteModal> createState() => _AddNoteModalState();
}

class _AddNoteModalState extends State<AddNoteModal> {
  final _title = TextEditingController();
  final _content = TextEditingController();
  final NoteService _service = NoteService();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final content = _content.text.trim();
    if (title.isEmpty || content.isEmpty) {
      setState(() => _error = 'Please enter title and content.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final doc = await _service.createNote(data: {'title': title, 'content': content}, userId: widget.userId);
      widget.onNoteAdded(doc);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'Failed to save note.');
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Add Note', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (_error != null) Padding(padding: const EdgeInsets.only(top:8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(controller: _content, decoration: const InputDecoration(labelText: 'Content'), maxLines: 5),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(onPressed: _loading ? null : _save, child: _loading ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)) : const Text('Save')),
          ])
        ]),
      ),
    );
  }
}