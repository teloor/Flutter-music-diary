import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:music_diary/models/music_entry.dart';
import 'package:music_diary/repositories/music_repository.dart';

// Events
abstract class MusicEntryEvent extends Equatable {
  const MusicEntryEvent();
  @override
  List<Object?> get props => [];
}

class SaveMusicEntry extends MusicEntryEvent {
  final MusicEntry entry;
  final XFile? imageFile;

  const SaveMusicEntry(this.entry, this.imageFile);

  @override
  List<Object?> get props => [entry, imageFile];
}

class UpdateMusicEntryEvent extends MusicEntryEvent {
  final MusicEntry entry;
  final XFile? imageFile;

  const UpdateMusicEntryEvent(this.entry, this.imageFile);

  @override
  List<Object?> get props => [entry, imageFile];
}

// States
abstract class MusicEntryState extends Equatable {
  const MusicEntryState();
  @override
  List<Object?> get props => [];
}

class MusicEntryInitial extends MusicEntryState {}

class MusicEntryLoading extends MusicEntryState {}

class MusicEntrySuccess extends MusicEntryState {}

class MusicEntryFailure extends MusicEntryState {
  final String error;
  const MusicEntryFailure(this.error);
  @override
  List<Object?> get props => [error];
}

// Bloc
class MusicEntryBloc extends Bloc<MusicEntryEvent, MusicEntryState> {
  final MusicRepository _repository;

  MusicEntryBloc({required MusicRepository repository})
    : _repository = repository,
      super(MusicEntryInitial()) {
    on<SaveMusicEntry>(_onSaveMusicEntry);
    on<UpdateMusicEntryEvent>(_onUpdateMusicEntry);
  }

  Future<void> _onSaveMusicEntry(
    SaveMusicEntry event,
    Emitter<MusicEntryState> emit,
  ) async {
    emit(MusicEntryLoading());
    try {
      await _repository.addMusicEntry(event.entry, event.imageFile);
      emit(MusicEntrySuccess());
    } catch (e) {
      emit(MusicEntryFailure(e.toString()));
    }
  }

  Future<void> _onUpdateMusicEntry(
    UpdateMusicEntryEvent event,
    Emitter<MusicEntryState> emit,
  ) async {
    emit(MusicEntryLoading());
    try {
      await _repository.updateMusicEntry(event.entry, event.imageFile);
      emit(MusicEntrySuccess());
    } catch (e) {
      emit(MusicEntryFailure(e.toString()));
    }
  }
}
