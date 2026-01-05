import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/models/note_model.dart';
import '../../../routes/app_routes.dart';

class HomeController extends GetxController {
  final NoteRepository _noteRepository = Get.find<NoteRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  // Observable variables
  final notes = <NoteModel>[].obs;
  final filteredNotes = <NoteModel>[].obs;
  final isLoading = true.obs;
  final isSearching = false.obs;
  final isOnline = true.obs;
  final searchController = TextEditingController();

  StreamSubscription? _notesSubscription;
  StreamSubscription? _connectivitySubscription;
  Timer? _searchDebounce;

  @override
  void onInit() {
    super.onInit();
    _checkConnectivity();
    _listenToNotes();
    _listenToConnectivity();
  }

  @override
  void onClose() {
    _notesSubscription?.cancel();
    _connectivitySubscription?.cancel();
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  // Listen to notes stream
  void _listenToNotes() {
    _notesSubscription = _noteRepository.getNotesStream().listen(
          (notesList) {
        notes.value = notesList;

        // Update filtered notes
        if (isSearching.value && searchController.text.isNotEmpty) {
          // Re-apply search filter
          searchNotes(searchController.text);
        } else {
          filteredNotes.value = notesList;
        }

        isLoading.value = false;
        print('📥 Loaded ${notesList.length} notes');
      },
      onError: (error) {
        isLoading.value = false;
        print('❌ Error loading notes: $error');
        Get.snackbar(
          'Error',
          'Failed to load notes',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
      },
    );
  }

  // Check connectivity
  Future<void> _checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    isOnline.value = connectivityResult != ConnectivityResult.none;
  }

  // Listen to connectivity changes
  void _listenToConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
          (ConnectivityResult result) {
        isOnline.value = result != ConnectivityResult.none;

        if (!isOnline.value) {
          Get.snackbar(
            'Offline',
            'You are currently offline',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.orange.withOpacity(0.1),
            colorText: Colors.orange,
            icon: const Icon(Icons.wifi_off, color: Colors.orange),
            duration: const Duration(seconds: 2),
          );
        } else {
          Get.snackbar(
            'Online',
            'Connection restored',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green.withOpacity(0.1),
            colorText: Colors.green,
            icon: const Icon(Icons.wifi, color: Colors.green),
            duration: const Duration(seconds: 2),
          );
        }
      },
    );
  }

  // Search notes with debouncing
  void searchNotes(String query) {
    // Cancel previous timer
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    // Debounce search for 300ms
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        isSearching.value = false;
        filteredNotes.value = notes;
        print('🔍 Search cleared');
      } else {
        isSearching.value = true;
        final searchQuery = query.toLowerCase();

        filteredNotes.value = notes.where((note) {
          return note.title.toLowerCase().contains(searchQuery) ||
              note.content.toLowerCase().contains(searchQuery);
        }).toList();

        print('🔍 Search: "$query" - Found ${filteredNotes.length} notes');
      }
    });
  }

  // Clear search
  void clearSearch() {
    searchController.clear();
    isSearching.value = false;
    filteredNotes.value = notes;
    print('🔍 Search cleared');
  }

  // Navigate to add note
  void goToAddNote() {
    Get.toNamed(AppRoutes.ADD_NOTE);
  }

  // Navigate to edit note
  void goToEditNote(NoteModel note) {
    Get.toNamed(AppRoutes.EDIT_NOTE, arguments: note);
  }

  // Delete note with confirmation
  Future<void> deleteNote(NoteModel note) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Note?'),
        content: Text('Are you sure you want to delete "${note.title}"?'),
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
      await _noteRepository.deleteNote(note.id, note.userId);
    }
  }

  // Logout
  Future<void> logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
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
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _authRepository.logout();
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }

  // Refresh notes (for pull-to-refresh)
  Future<void> refreshNotes() async {
    // The stream already handles real-time updates
    // Just show a brief delay for UX
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
