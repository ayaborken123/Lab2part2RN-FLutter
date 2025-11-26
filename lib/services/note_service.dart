// lib/services/note_service.dart
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'appwrite_config.dart';

class NoteService {
  final Databases _databases = Databases(AppwriteConfig.client);

  // Get notes filtered by userId
  Future<List<Document>> getNotes({required String userId}) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        queries: [Query.equal('userId', userId)],
      );
      return response.documents;
    } catch (e) {
      rethrow;
    }
  }

  // Create note (no named read/write parameters here)
  Future<Document> createNote({
    required Map<String, dynamic> data,
    required String userId,
  }) async {
    try {
      final doc = await _databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        documentId: ID.unique(),
        data: {
          ...data,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'userId': userId,
        },
      );
      return doc;
    } catch (e) {
      rethrow;
    }
  }

  // Update note
  Future<Document> updateNote(String noteId, Map<String, dynamic> data) async {
    try {
      final updated = await _databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        documentId: noteId,
        data: {
          ...data,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
      return updated;
    } catch (e) {
      rethrow;
    }
  }

  // Delete note
  Future<void> deleteNote(String noteId) async {
    try {
      await _databases.deleteDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        documentId: noteId,
      );
    } catch (e) {
      rethrow;
    }
  }
}