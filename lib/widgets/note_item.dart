import 'package:flutter/material.dart';
import 'package:appwrite/models.dart';
import '../services/note_service.dart';

class NoteItem extends StatefulWidget {
  final Document note;
  final Function(String) onDelete;
  const NoteItem({super.key, required this.note, required this.onDelete});

  @override
  State<NoteItem> createState() => _NoteItemState();
}

class _NoteItemState extends State<NoteItem> {
  final NoteService _service = NoteService();
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final title = widget.note.data['title'] ?? '';
    final content = widget.note.data['content'] ?? '';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        subtitle: Text(content, maxLines: 3, overflow: TextOverflow.ellipsis),
        trailing: _deleting ? const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2)) : IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('Delete'),
              content: const Text('Delete this note?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
              ],
            ));
            if (confirmed == true) {
              setState(() { _deleting = true; });
              try {
                await _service.deleteNote(widget.note.$id);
                widget.onDelete(widget.note.$id);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Delete failed')));
              } finally { if (mounted) setState(() { _deleting = false; }); }
            }
          }
        ),
      ),
    );
  }
}