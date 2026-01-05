import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import 'widgets/note_card.dart';
import 'widgets/search_bar_widget.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/values/app_dimensions.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => controller.isSearching.value
            ? const Text('Search Notes')
            : const Text('My Notes')),
        actions: [
          Obx(() => controller.isSearching.value
              ? IconButton(
            icon: const Icon(Icons.close),
            onPressed: controller.clearSearch,
          )
              : IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              controller.isSearching.value = true;
            },
          )),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: controller.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar - shows when searching
          Obx(() => controller.isSearching.value
              ? Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            child: SearchBarWidget(
              controller: controller.searchController,
              onChanged: controller.searchNotes,
              onClear: controller.clearSearch,
            ),
          )
              : const SizedBox.shrink()),

          // Notes grid
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.notes.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              // Show filtered notes when searching, otherwise show all notes
              final notesToShow = controller.filteredNotes;

              if (notesToShow.isEmpty && controller.isSearching.value) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 100,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notes found',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try searching with different keywords',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (notesToShow.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.note_outlined,
                        size: 100,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notes yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to create your first note',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshNotes,
                child: GridView.builder(
                  padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: notesToShow.length,
                  itemBuilder: (context, index) {
                    final note = notesToShow[index];
                    return NoteCard(
                      note: note,
                      onTap: () => controller.goToEditNote(note),
                      onDelete: () => controller.deleteNote(note),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.goToAddNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
