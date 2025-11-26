import 'package:flutter/material.dart';
import 'package:appwrite/models.dart';
import '../services/note_service.dart';

class EditNoteModal extends StatefulWidget {
  final Document note;
  final Function(Document) onUpdated;
  final String userId;
  const EditNoteModal({super.key, required this.note, required this.onUpdated, required this.userId});

  @override
  State<EditNoteModal> createState() => _EditNoteModalState();
}

class _EditNoteModalState extends State<EditNoteModal> {
  late TextEditingController _title;
  late TextEditingController _content;
  final NoteService _service = NoteService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note.data['title'] ?? '');
    _content = TextEditingController(text: widget.note.data['content'] ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty || _content.text.trim().isEmpty) return;
    setState(() { _loading = true; });
    try {
      final updated = await _service.updateNote(widget.note.$id, {'title': _title.text.trim(), 'content': _content.text.trim()}, widget.userId);
      widget.onUpdated(updated);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update failed')));
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Edit Note', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(controller: _content, decoration: const InputDecoration(labelText: 'Content'), maxLines: 5),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(onPressed: _loading ? null : _save, child: _loading ? const CircularProgressIndicator() : const Text('Save')),
          ])
        ]),
      ),
    );
  }
}