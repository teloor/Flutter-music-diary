import 'package:flutter/material.dart';
import 'package:music_diary/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:music_diary/blocs/music_list/music_list_bloc.dart';
import 'package:music_diary/models/music_entry.dart';
import 'package:music_diary/screens/add_record_screen.dart';
import 'package:music_diary/screens/music_detail_screen.dart';
import 'package:music_diary/widgets/custom_app_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tagInputController = TextEditingController();

  String _selectedType = 'Усі';
  int? _selectedMinRating;
  final List<String> _selectedTags = [];

  @override
  void initState() {
    super.initState();
    context.read<MusicListBloc>().add(LoadMusicList());
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<MusicListBloc>().add(
      FilterMusicList(
        searchQuery: _searchController.text,
        typeFilter: _selectedType,
        minRating: _selectedMinRating,
        tagFilters: _selectedTags,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: AppStrings.appTitle,
        isHomeScreen: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 24.0,
                  top: 24.0,
                  right: 40.0,
                ),
                child: _buildFiltersSection(context),
              ),
              const SizedBox(height: 20),
              Text(
                'Мої записи',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<MusicListBloc, MusicListState>(
                  builder: (context, state) {
                    if (state is MusicListLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is MusicListLoaded) {
                      return Scrollbar(
                        controller: _scrollController,
                        thumbVisibility: true,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.only(
                            left: 24.0,
                            bottom: 24.0,
                            right: 40.0,
                          ),
                          itemCount: state.musicList.length,
                          itemBuilder: (context, index) {
                            final entry = state.musicList[index];
                            return _buildMusicEntryCard(
                              entry: entry,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MusicDetailScreen(entry: entry),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    } else if (state is MusicListError) {
                      return Center(child: Text('Error: ${state.message}'));
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecordScreen()),
          );
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        label: const Text('Додати новий запис'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Фільтри',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Пошук за назвою...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Тип запису:",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    children: ['Усі', 'Трек', 'Альбом'].map((type) {
                      return FilterChip(
                        label: Text(type),
                        selected: _selectedType == type,
                        onSelected: (selected) {
                          setState(() {
                            _selectedType = type;
                          });
                          _applyFilters();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            // Rating Filter
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Мінімальна оцінка:",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    value: _selectedMinRating,
                    decoration: const InputDecoration(
                      hintText: 'Будь-яка',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Будь-яка'),
                      ),
                      ...List.generate(5, (index) {
                        final rating = index + 1;
                        return DropdownMenuItem(
                          value: rating,
                          child: Row(
                            children: [
                              Text('$rating '),
                              ...List.generate(
                                rating,
                                (_) => const Icon(
                                  Icons.star,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedMinRating = value;
                      });
                      _applyFilters();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Text(
          "Теги:",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _tagInputController,
          decoration: const InputDecoration(
            hintText: 'Введіть тег і натисніть Enter...',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty && !_selectedTags.contains(value)) {
              setState(() {
                _selectedTags.add(value);
                _tagInputController.clear();
              });
              _applyFilters();
            }
          },
        ),
        const SizedBox(height: 8),
        if (_selectedTags.isNotEmpty)
          Wrap(
            spacing: 8.0,
            children: _selectedTags.map((tag) {
              return Chip(
                label: Text(tag),
                onDeleted: () {
                  setState(() {
                    _selectedTags.remove(tag);
                  });
                  _applyFilters();
                },
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildMusicEntryCard({
    required MusicEntry entry,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                  image: entry.coverUrl != null
                      ? DecorationImage(
                          image: NetworkImage(entry.coverUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: entry.coverUrl == null
                    ? const Icon(Icons.music_note, color: Colors.grey)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      entry.subtitle,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < entry.rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      children: entry.tags
                          .map(
                            (tag) => Chip(
                              label: Text(tag),
                              padding: EdgeInsets.zero,
                              labelStyle: const TextStyle(fontSize: 12),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
