import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:music_diary/models/music_entry.dart';
import 'package:music_diary/repositories/music_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'music_list_event.dart';
part 'music_list_state.dart';

class MusicListBloc extends Bloc<MusicListEvent, MusicListState> {
  final MusicRepository _musicRepository;
  StreamSubscription? _musicSubscription;
  List<MusicEntry> _allMusicEntries = [];

  MusicListBloc({required MusicRepository musicRepository})
    : _musicRepository = musicRepository,
      super(MusicListInitial()) {
    on<LoadMusicList>(_onLoadMusicList);
    on<UpdateMusicList>(_onUpdateMusicList);
    on<FilterMusicList>(_onFilterMusicList);
  }

  Future<void> _onLoadMusicList(
    LoadMusicList event,
    Emitter<MusicListState> emit,
  ) async {
    emit(MusicListLoading());
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _musicSubscription?.cancel();
        _musicSubscription = _musicRepository
            .getMusicEntries(user.uid)
            .listen((entries) => add(UpdateMusicList(entries)));
      } else {
        emit(const MusicListError('User not logged in'));
      }
    } catch (e) {
      emit(MusicListError(e.toString()));
    }
  }

  void _onUpdateMusicList(UpdateMusicList event, Emitter<MusicListState> emit) {
    _allMusicEntries = event.musicList;
    emit(MusicListLoaded(_allMusicEntries));
  }

  void _onFilterMusicList(FilterMusicList event, Emitter<MusicListState> emit) {
    List<MusicEntry> filteredList = List.from(_allMusicEntries);

    if (event.searchQuery.isNotEmpty) {
      filteredList = filteredList.where((entry) {
        return entry.title.toLowerCase().contains(
              event.searchQuery.toLowerCase(),
            ) ||
            entry.subtitle.toLowerCase().contains(
              event.searchQuery.toLowerCase(),
            );
      }).toList();
    }

    if (event.typeFilter != null && event.typeFilter != 'Усі') {
      filteredList = filteredList.where((entry) {
        // Support both old subtitle format and new type field
        return (entry.type == event.typeFilter) ||
            (entry.subtitle.contains(event.typeFilter!));
      }).toList();
    }

    if (event.minRating != null) {
      filteredList = filteredList.where((entry) {
        return entry.rating >= event.minRating!;
      }).toList();
    }

    if (event.tagFilters.isNotEmpty) {
      filteredList = filteredList.where((entry) {
        return event.tagFilters.every(
          (filterTag) => entry.tags.any(
            (entryTag) =>
                entryTag.toLowerCase().contains(filterTag.toLowerCase()),
          ),
        );
      }).toList();
    }

    emit(MusicListLoaded(filteredList));
  }

  @override
  Future<void> close() {
    _musicSubscription?.cancel();
    return super.close();
  }
}
