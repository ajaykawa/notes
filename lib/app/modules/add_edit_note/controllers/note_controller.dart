import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/note_model.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/services/firebase_service.dart';

class NoteController extends GetxController {
  final NoteRepository _noteRepository = Get.find<NoteRepository>();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  // Observable variables
  final isLoading = false.obs;
  final colorIndex = 0.obs;

  // Form
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  // Current note for editing
  NoteModel? currentNote;

  @override
  void onInit() {
    super.onInit();
    // Get note from arguments if editing
    if (Get.arguments != null && Get.arguments is NoteModel) {
      prepareForEdit(Get.arguments as NoteModel);
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    contentController.dispose();
    super.onClose();
  }

  // Change color
  void changeColor(int index) {
    colorIndex.value = index;
  }

  // Prepare for adding new note
  void prepareForAdd() {
    currentNote = null;
    titleController.clear();
    contentController.clear();
    colorIndex.value = 0;
  }

  // Prepare for editing
  void prepareForEdit(NoteModel note) {
    currentNote = note;
    titleController.text = note.title;
    contentController.text = note.content;
    colorIndex.value = note.colorIndex;
    print('📝 Editing note: ${note.id}');
  }

  // Save note (create or update)
  Future<void> saveNote() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty) {
      Get.snackbar(
        'Error',
        'Title is required',
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    isLoading.value = true;

    try {
      final userId = _firebaseService.currentUserId;

      if (userId == null) {
        Get.snackbar('Error', 'User not logged in');
        isLoading.value = false;
        return;
      }

      if (currentNote == null) {
        // CREATE new note
        final note = NoteModel(
          id: '', // Firestore will auto-generate
          userId: userId,
          title: title,
          content: content,
          colorIndex: colorIndex.value,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        print('➕ Creating new note: $title');
        final success = await _noteRepository.createNote(note);

        if (success) {
          print('✅ Note created successfully');
          Get.back(); // Go back to home
          // No need to refresh - stream will auto-update!
        }
      } else {
        // UPDATE existing note
        final updatedNote = currentNote!.copyWith(
          title: title,
          content: content,
          colorIndex: colorIndex.value,
          updatedAt: DateTime.now(),
        );

        print('📝 Updating note: ${currentNote!.id}');
        final success = await _noteRepository.updateNote(updatedNote);

        if (success) {
          print('✅ Note updated successfully');
          Get.back(); // Go back to home
          // No need to refresh - stream will auto-update!
        }
      }
    } catch (e) {
      print('❌ Error saving note: $e');
      Get.snackbar(
        'Error',
        'Failed to save note: ${e.toString()}',
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Delete note
  Future<void> deleteNote() async {
    if (currentNote == null) return;

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Note?'),
        content: Text('Are you sure you want to delete "${currentNote!.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        isLoading.value = true;

        print('🗑️ Deleting note: ${currentNote!.id}');
        final success = await _noteRepository.deleteNote(
          currentNote!.id,
          currentNote!.userId,
        );

        if (success) {
          print('✅ Note deleted successfully');
          Get.back(); // Go back to home
          // No need to refresh - stream will auto-update!
        }
      } catch (e) {
        print('❌ Error deleting note: $e');
        Get.snackbar(
          'Error',
          'Failed to delete note: ${e.toString()}',
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      } finally {
        isLoading.value = false;
      }
    }
  }
}
