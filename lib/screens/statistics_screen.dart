import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:music_diary/blocs/music_list/music_list_bloc.dart';
import 'package:music_diary/models/music_entry.dart';
import 'package:music_diary/widgets/custom_app_bar.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomAppBar(
        title: 'Статистика',
        showStatsAction: false,
        isHomeScreen: false,
      ),
      body: BlocBuilder<MusicListBloc, MusicListState>(
        builder: (context, state) {
          if (state is MusicListLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is MusicListError) {
            return Center(child: Text('Помилка: ${state.message}'));
          } else if (state is MusicListLoaded) {
            final entries = state.musicList;
            return _buildContent(context, entries);
          }
          return const Center(child: Text('Немає даних'));
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<MusicEntry> entries) {
    // 1. Total and Average
    final totalRecords = entries.length;
    final averageRating = entries.isEmpty
        ? 0.0
        : entries.map((e) => e.rating).reduce((a, b) => a + b) / entries.length;

    // 2. Top Tags
    final allTags = entries.expand((e) => e.tags).toList();
    final tagCounts = <String, int>{};
    for (var tag in allTags) {
      tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
    }
    final sortedTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topTags = sortedTags.take(5).toList();

    // 3. Top Artists
    final artistCounts = <String, int>{};
    for (var entry in entries) {
      final parts = entry.subtitle.split(' • ');
      final artist = parts.length > 1
          ? parts.sublist(1).join(' • ')
          : entry.subtitle;
      artistCounts[artist] = (artistCounts[artist] ?? 0) + 1;
    }
    final sortedArtists = artistCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topArtists = sortedArtists.take(3).map((e) => e.key).join(', ');

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Data Sections
            _buildDataRow(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Усього записів: ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('$totalRecords'),
                  const SizedBox(width: 32),
                  const Text(
                    'Середня оцінка: ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(averageRating.toStringAsFixed(1)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _buildDataRow(
              child: Column(
                children: [
                  const Text(
                    'Топ-5 тегів:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  if (topTags.isEmpty)
                    Text(
                      'Немає тегів',
                      style: TextStyle(color: Colors.grey.shade700),
                    )
                  else
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8.0,
                      children: topTags.map((e) {
                        return Text(
                          '#${e.key} (${e.value})',
                          style: TextStyle(color: Colors.grey.shade700),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _buildDataRow(
              child: Column(
                children: [
                  const Text(
                    'Топ-3 виконавці:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    topArtists.isEmpty ? 'Немає виконавців' : topArtists,
                    style: TextStyle(color: Colors.grey.shade700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Chart Section
            const Center(
              child: Text(
                'Активність за останні 6 місяців',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              // Use SizedBox instead of Expanded in SingleChildScrollView
              height: 200, // Fixed height for chart
              child: _buildChart(entries),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<MusicEntry> entries) {
    // Generate last 6 months
    final now = DateTime.now();
    final months = <DateTime>[];
    for (int i = 5; i >= 0; i--) {
      months.add(DateTime(now.year, now.month - i, 1));
    }

    // Count per month
    // Map key: "Year-Month"
    final counts = <String, int>{};
    for (var entry in entries) {
      if (entry.addedDate != null) {
        final key = '${entry.addedDate!.year}-${entry.addedDate!.month}';
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }

    // Determine max for scaling
    int maxCount = 0;
    for (var m in months) {
      final key = '${m.year}-${m.month}';
      final c = counts[key] ?? 0;
      if (c > maxCount) maxCount = c;
    }
    if (maxCount == 0) maxCount = 1; // Avoid division by zero

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: months.map((m) {
          final key = '${m.year}-${m.month}';
          final count = counts[key] ?? 0;
          final fraction = count / maxCount;
          // Ensure at least a tiny bit visible if 0? No, 0 should be 0 height effectively or empty.
          // But UI looks better with min height or just label.
          // Let's use 0 height for 0.

          return _buildBar(
            _monthName(m.month),
            fraction == 0
                ? 0.02
                : fraction, // Min height for visibility of empty bars or just 0
            count > 0 ? Colors.blue.shade400 : Colors.grey.shade300,
            '$count записів',
          );
        }).toList(),
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      'Січ',
      'Лют',
      'Бер',
      'Кві',
      'Тра',
      'Чер',
      'Лип',
      'Сер',
      'Вер',
      'Жов',
      'Лис',
      'Гру',
    ];
    return names[month - 1];
  }

  Widget _buildDataRow({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: child),
    );
  }

  Widget _buildBar(
    String label,
    double heightFraction,
    Color color,
    String description,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Tooltip(
              message: description,
              child: Container(
                width: 40,
                // heightFraction is relative to available height
                height:
                    (constraints.maxHeight - 50) *
                    heightFraction, // Subtract text space
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        );
      },
    );
  }
}
