import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:music_diary/models/music_entry.dart';
import 'package:uuid/uuid.dart';
import 'dart:typed_data';

abstract class MusicRepository {
  Stream<List<MusicEntry>> getMusicEntries(String userId);
  Future<void> addMusicEntry(MusicEntry entry, XFile? imageFile);
  Future<void> updateMusicEntry(MusicEntry entry, XFile? imageFile);
  Future<void> deleteMusicEntry(String id);
  Future<String> uploadCoverImage(XFile imageFile, String userId);
}

class FirestoreMusicRepository implements MusicRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final Uuid _uuid;

  FirestoreMusicRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _uuid = const Uuid();

  @override
  Stream<List<MusicEntry>> getMusicEntries(String userId) {
    return _firestore
        .collection('music_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MusicEntry.fromDocument(doc))
              .toList();
        });
  }

  @override
  Future<void> addMusicEntry(MusicEntry entry, XFile? imageFile) async {
    String? imageUrl;
    if (imageFile != null) {
      imageUrl = await uploadCoverImage(imageFile, entry.userId);
    }

    final newEntry = entry.copyWith(
      coverUrl: imageUrl,
      id: entry.id.isEmpty ? _uuid.v4() : entry.id,
    );

    final Map<String, dynamic> entryData = newEntry.toMap();
    entryData['createdAt'] = FieldValue.serverTimestamp();

    await _firestore
        .collection('music_entries')
        .doc(newEntry.id)
        .set(entryData);
  }

  @override
  Future<void> updateMusicEntry(MusicEntry entry, XFile? imageFile) async {
    String? imageUrl = entry.coverUrl;
    if (imageFile != null) {
      imageUrl = await uploadCoverImage(imageFile, entry.userId);
    }

    final updatedEntry = entry.copyWith(coverUrl: imageUrl);

    await _firestore
        .collection('music_entries')
        .doc(updatedEntry.id)
        .update(updatedEntry.toMap());
  }

  @override
  Future<void> deleteMusicEntry(String id) async {
    await _firestore.collection('music_entries').doc(id).delete();
  }

  @override
  Future<String> uploadCoverImage(XFile imageFile, String userId) async {
    final String fileName = '${_uuid.v4()}.jpg';
    final Reference ref = _storage
        .ref()
        .child('users')
        .child(userId)
        .child('covers')
        .child(fileName);

    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      customMetadata: {'picked-file-path': imageFile.path},
    );

    final Uint8List fileBytes = await imageFile.readAsBytes();
    final UploadTask uploadTask = ref.putData(fileBytes, metadata);

    final TaskSnapshot snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }
}
