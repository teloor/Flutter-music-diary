import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:music_diary/blocs/music_entry/music_entry_bloc.dart';
import 'package:music_diary/models/music_entry.dart';
import 'package:music_diary/repositories/music_repository.dart';
import 'package:music_diary/widgets/custom_app_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddRecordScreen extends StatelessWidget {
  final MusicEntry? entryToEdit;

  const AddRecordScreen({super.key, this.entryToEdit});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MusicEntryBloc(repository: context.read<FirestoreMusicRepository>()),
      child: _AddRecordScreenContent(entryToEdit: entryToEdit),
    );
  }
}

class _AddRecordScreenContent extends StatefulWidget {
  final MusicEntry? entryToEdit;

  const _AddRecordScreenContent({this.entryToEdit});

  @override
  State<_AddRecordScreenContent> createState() =>
      _AddRecordScreenContentState();
}

class _AddRecordScreenContentState extends State<_AddRecordScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _yearController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();

  String _selectedType = 'Трек';
  int _rating = 0;
  final List<String> _tags = [];
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  bool get _isEditing => widget.entryToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final entry = widget.entryToEdit!;
      _titleController.text = entry.title;
      // Extract artist from subtitle "Type • Artist"
      final parts = entry.subtitle.split(' • ');
      if (parts.length > 1) {
        _selectedType = parts[0];
        _artistController.text = parts.sublist(1).join(' • ');
      } else {
        _artistController.text = entry.subtitle;
      }
      _yearController.text = entry.releaseYear?.toString() ?? '';
      _notesController.text = entry.notes ?? '';
      _tags.addAll(entry.tags);
      _rating = entry.rating;
      if (entry.type != null && ['Трек', 'Альбом'].contains(entry.type)) {
        _selectedType = entry.type!;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _yearController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _addTag(String tag) {
    final cleanTag = tag.trim();
    if (cleanTag.isNotEmpty && !_tags.contains(cleanTag)) {
      setState(() {
        _tags.add(cleanTag);
        _tagsController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImage = pickedFile;
        _imageBytes = bytes;
      });
    }
  }

  void _saveRecord() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to save.')),
      );
      return;
    }

    // Auto-add pending tag if text field is not empty
    if (_tagsController.text.trim().isNotEmpty) {
      _addTag(_tagsController.text);
    }

    final entry = MusicEntry(
      id: _isEditing ? widget.entryToEdit!.id : '',
      userId: user.uid,
      title: _titleController.text,
      subtitle: '${_selectedType} • ${_artistController.text}',
      tags: _tags,
      rating: _rating,
      type: _selectedType,
      notes: _notesController.text,
      releaseYear: int.tryParse(_yearController.text),
      coverUrl: _isEditing ? widget.entryToEdit!.coverUrl : null,
    );

    if (_isEditing) {
      context.read<MusicEntryBloc>().add(
        UpdateMusicEntryEvent(entry, _selectedImage),
      );
    } else {
      context.read<MusicEntryBloc>().add(SaveMusicEntry(entry, _selectedImage));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing ? 'Редагування запису' : 'Додавання нового запису',
      ),
      body: BlocConsumer<MusicEntryBloc, MusicEntryState>(
        listener: (context, state) {
          if (state is MusicEntrySuccess) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _isEditing
                      ? 'Запис успішно оновлено!'
                      : 'Запис успішно збережено!',
                ),
              ),
            );
          } else if (state is MusicEntryFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Помилка: ${state.error}')));
          }
        },
        builder: (context, state) {
          if (state is MusicEntryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isEditing ? 'Що редагуєш?' : 'Що додаєш?',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedType,
                        isExpanded: true,
                        items: ['Трек', 'Альбом'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedType = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Form
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextField(
                              'Назва',
                              _titleController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Обов\'язкове поле';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              'Виконавець',
                              _artistController,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Обов\'язкове поле';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              'Рік',
                              _yearController,
                              isNumber: true,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final year = int.tryParse(value);
                                  if (year == null ||
                                      year < 1900 ||
                                      year > DateTime.now().year + 1) {
                                    return 'Некоректний рік';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            const Text(
                              'Оцінка: (1–5)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(5, (index) {
                                return IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _rating = index + 1;
                                    });
                                  },
                                  icon: Icon(
                                    index < _rating
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                    size: 24,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                );
                              }),
                            ),
                            const SizedBox(height: 16),

                            TextField(
                              controller: _notesController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText: 'Ваші нотатки...',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            TextField(
                              controller: _tagsController,
                              decoration: const InputDecoration(
                                hintText:
                                    'Теги (через кому): джаз, весна, rock',
                                border: OutlineInputBorder(),
                              ),
                              onSubmitted: _addTag,
                            ),
                            if (_tags.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8.0,
                                children: _tags.map((tag) {
                                  return Chip(
                                    label: Text(tag),
                                    onDeleted: () => _removeTag(tag),
                                  );
                                }).toList(),
                              ),
                            ],

                            const SizedBox(height: 32),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: _saveRecord,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue.shade700,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 16,
                                    ),
                                  ),
                                  child: Text(
                                    _isEditing ? 'Оновити' : 'Зберегти',
                                  ),
                                ),
                                const SizedBox(width: 16),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.grey.shade300,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 16,
                                    ),
                                  ),
                                  child: const Text('Скасувати'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),

                      // Right Column: Image Placeholder
                      Expanded(
                        flex: 1,
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                height: 200,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade400,
                                    style: BorderStyle.solid,
                                  ),
                                  image: _imageBytes != null
                                      ? DecorationImage(
                                          image: MemoryImage(_imageBytes!),
                                          fit: BoxFit.cover,
                                        )
                                      : (widget.entryToEdit?.coverUrl != null
                                            ? DecorationImage(
                                                image: NetworkImage(
                                                  widget.entryToEdit!.coverUrl!,
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null),
                                ),
                                child:
                                    (_imageBytes == null &&
                                        widget.entryToEdit?.coverUrl == null)
                                    ? const Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.camera_alt,
                                              color: Colors.grey,
                                              size: 40,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Обкладинка',
                                              style: TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _pickImage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Завантажити'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: label,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            errorStyle: const TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}
