import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../services/firebase_service.dart';
import '../models/note_model.dart';

class NoteRepository {
  final FirebaseService _firebaseService = FirebaseService();

  // Get Notes Stream for current user
  Stream<List<NoteModel>> getNotesStream() {
    final userId = _firebaseService.currentUserId;

    if (userId == null) {
      return Stream.value([]);
    }

    return _firebaseService.firestore
        .collection('notes')
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NoteModel.fromFirestore(doc)).toList();
    });
  }

  // Create Note
  Future<bool> createNote(NoteModel note) async {
    try {
      final userId = _firebaseService.currentUserId;

      if (userId == null) {
        Get.snackbar('Error', 'User not logged in');
        return false;
      }

      final noteWithUser = note.copyWith(userId: userId);

      await _firebaseService.firestore
          .collection('notes')
          .add(noteWithUser.toFirestore());

      Get.snackbar(
        'Success',
        'Note created successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create note: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  // Update Note
  Future<bool> updateNote(NoteModel note) async {
    try {
      final userId = _firebaseService.currentUserId;

      if (userId == null) {
        Get.snackbar('Error', 'User not logged in');
        return false;
      }

      // Security check: ensure user owns this note
      if (note.userId != userId) {
        Get.snackbar('Error', 'Unauthorized action');
        return false;
      }

      final updatedNote = note.copyWith(updatedAt: DateTime.now());

      await _firebaseService.firestore
          .collection('notes')
          .doc(note.id)
          .update(updatedNote.toFirestore());

      Get.snackbar(
        'Success',
        'Note updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update note: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  // Delete Note
  Future<bool> deleteNote(String noteId, String noteUserId) async {
    try {
      final userId = _firebaseService.currentUserId;

      if (userId == null) {
        Get.snackbar('Error', 'User not logged in');
        return false;
      }

      // Security check: ensure user owns this note
      if (noteUserId != userId) {
        Get.snackbar('Error', 'Unauthorized action');
        return false;
      }

      await _firebaseService.firestore
          .collection('notes')
          .doc(noteId)
          .delete();

      Get.snackbar(
        'Success',
        'Note deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete note: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  // Get Single Note
  Future<NoteModel?> getNoteById(String noteId) async {
    try {
      final doc = await _firebaseService.firestore
          .collection('notes')
          .doc(noteId)
          .get();

      if (doc.exists) {
        return NoteModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch note',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  // Search Notes
  Future<List<NoteModel>> searchNotes(String query) async {
    try {
      final userId = _firebaseService.currentUserId;

      if (userId == null) {
        return [];
      }

      final snapshot = await _firebaseService.firestore
          .collection('notes')
          .where('userId', isEqualTo: userId)
          .get();

      final allNotes = snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();

      // Filter notes by title (client-side search)
      final searchQuery = query.toLowerCase();
      return allNotes.where((note) {
        return note.title.toLowerCase().contains(searchQuery) ||
            note.content.toLowerCase().contains(searchQuery);
      }).toList();
    } catch (e) {
      return [];
    }
  }
}
