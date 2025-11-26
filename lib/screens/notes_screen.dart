import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:appwrite/models.dart';
import '../providers/auth_provider.dart';
import '../services/note_service.dart';
import '../widgets/note_item.dart';
import '../widgets/add_note_modal.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final NoteService _noteService = NoteService();
  List<Document> _notes = [];
  bool _isLoading = true;

  Future<void> _fetchNotes() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user == null) return;
    setState(() { _isLoading = true; });
    try {
      final docs = await _noteService.getNotes(userId: auth.user!.$id);
      setState(() { _notes = docs; });
    } catch (e) {
      debugPrint('Fetch notes error: $e');
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchNotes());
  }

  Future<void> _onNoteAdded(Document doc) async {
    setState(() { _notes.insert(0, doc); });
  }

  Future<void> _onNoteDeleted(String id) async {
    setState(() { _notes.removeWhere((d) => d.$id == id); });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Notes')),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _notes.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: const [Text("You don't have any notes yet."), SizedBox(height:8), Text('Tap + to create one.')]))
          : RefreshIndicator(
              onRefresh: _fetchNotes,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notes.length,
                itemBuilder: (ctx, i) => NoteItem(note: _notes[i], onDelete: _onNoteDeleted),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => AddNoteModal(onNoteAdded: _onNoteAdded, userId: auth.user!.$id),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}