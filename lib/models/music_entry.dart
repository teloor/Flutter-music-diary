import 'package:cloud_firestore/cloud_firestore.dart';

class MusicEntry {
  final String id;
  final String userId;
  final String title;
  final String subtitle;
  final List<String> tags;
  final int rating;
  final String? coverUrl;
  final String? type; // 'Трек' or 'Альбом'
  final String? notes;
  final int? releaseYear;
  final DateTime? addedDate;

  const MusicEntry({
    required this.id,
    required this.userId,
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.rating,
    this.coverUrl,
    this.type,
    this.notes,
    this.releaseYear,
    this.addedDate,
  });

  MusicEntry copyWith({
    String? id,
    String? userId,
    String? title,
    String? subtitle,
    List<String>? tags,
    int? rating,
    String? coverUrl,
    String? type,
    String? notes,
    int? releaseYear,
    DateTime? addedDate,
  }) {
    return MusicEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      tags: tags ?? this.tags,
      rating: rating ?? this.rating,
      coverUrl: coverUrl ?? this.coverUrl,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      releaseYear: releaseYear ?? this.releaseYear,
      addedDate: addedDate ?? this.addedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'subtitle': subtitle,
      'tags': tags,
      'rating': rating,
      'coverUrl': coverUrl,
      'type': type,
      'notes': notes,
      'releaseYear': releaseYear,
      // 'createdAt' is handled by the server on creation, or we can preserve it.
      // For this simplified app, we'll keep the existing behavior or just omit it here
      // if we assume repository handles it.
      // Current Repos use .set(musicEntry.toMap())?
      // If we keep 'createdAt': FieldValue.serverTimestamp(), it updates on every edit.
      // Let's remove it from here and handle it in Repository if it's a new item.
      // BUT existing code had: 'createdAt': FieldValue.serverTimestamp(),
      // I will keeping it simple: Read keys from map.
    };
  }

  factory MusicEntry.fromMap(Map<String, dynamic> map, String id) {
    return MusicEntry(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      rating: map['rating']?.toInt() ?? 0,
      coverUrl: map['coverUrl'],
      type: map['type'],
      notes: map['notes'],
      releaseYear: map['releaseYear']?.toInt(),
      addedDate: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  factory MusicEntry.fromDocument(DocumentSnapshot doc) {
    return MusicEntry.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }
}
