part of 'music_list_bloc.dart';

abstract class MusicListEvent extends Equatable {
  const MusicListEvent();

  @override
  List<Object?> get props => [];
}

class LoadMusicList extends MusicListEvent {}

class UpdateMusicList extends MusicListEvent {
  final List<MusicEntry> musicList;

  const UpdateMusicList(this.musicList);

  @override
  List<Object?> get props => [musicList];
}

class FilterMusicList extends MusicListEvent {
  final String searchQuery;
  final String? typeFilter; // 'Усі', 'Трек', 'Альбом'
  final int? minRating;
  final List<String> tagFilters;

  const FilterMusicList({
    this.searchQuery = '',
    this.typeFilter,
    this.minRating,
    this.tagFilters = const [],
  });

  @override
  List<Object?> get props => [searchQuery, typeFilter, minRating, tagFilters];
}
