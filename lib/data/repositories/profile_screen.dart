import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/profile_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _gender = 'm';
  String? _photoPath;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final profile = ref.read(profileProvider);
    _nameController.text = profile.name;
    _ageController.text = profile.age.toString();
    _gender = profile.gender;
    _weightController.text = profile.weight.toString();
    _heightController.text = profile.height.toString();
    _photoPath = profile.photoPath;
  }

  void _saveProfile() {
    final notifier = ref.read(profileProvider.notifier);
    notifier.updateName(_nameController.text.trim());
    notifier.updateAge(int.tryParse(_ageController.text) ?? 25);
    notifier.updateGender(_gender);
    notifier.updateWeight(double.tryParse(_weightController.text) ?? 70);
    notifier.updateHeight(double.tryParse(_heightController.text) ?? 170);
    notifier.updatePhoto(_photoPath);

    setState(() => _isEditing = false);
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Сделать фото'),
              onTap: () async {
                Navigator.pop(ctx);
                final photo = await _picker.pickImage(source: ImageSource.camera);
                if (photo != null) {
                  setState(() => _photoPath = photo.path);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Выбрать из галереи'),
              onTap: () async {
                Navigator.pop(ctx);
                final photo = await _picker.pickImage(source: ImageSource.gallery);
                if (photo != null) {
                  setState(() => _photoPath = photo.path);
                }
              },
            ),
            if (_photoPath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Удалить фото', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _photoPath = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Профиль', style: Theme.of(context).textTheme.headlineLarge),
                  IconButton(
                    icon: Icon(_isEditing ? Icons.check : Icons.edit_rounded),
                    onPressed: () {
                      if (_isEditing) {
                        _saveProfile();
                      } else {
                        _loadProfile();
                        setState(() => _isEditing = true);
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Фото профиля
              GestureDetector(
                onTap: _isEditing ? _pickImage : null,
                child: Stack(
                  children: [
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.surfaceColor,
                        border: Border.all(color: AppTheme.primaryColor, width: 3),
                        image: _photoPath != null
                            ? DecorationImage(
                                image: FileImage(File(_photoPath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _photoPath == null
                          ? Icon(
                              _gender == 'm' ? Icons.person : Icons.person_2,
                              size: 70,
                              color: Colors.grey[600],
                            )
                          : null,
                    ),
                    if (_isEditing)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Имя
              _buildField(
                label: 'Имя',
                controller: _nameController,
                enabled: _isEditing,
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              // Возраст
              _buildField(
                label: 'Возраст',
                controller: _ageController,
                enabled: _isEditing,
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 16),

              // Пол
              Text('Пол', style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _isEditing ? () => setState(() => _gender = 'm') : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _gender == 'm'
                              ? AppTheme.primaryColor.withOpacity(0.2)
                              : AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _gender == 'm' ? AppTheme.primaryColor : Colors.white10,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.male, color: _gender == 'm' ? AppTheme.primaryColor : Colors.grey),
                            const SizedBox(width: 8),
                            Text('Мужской', style: TextStyle(color: _gender == 'm' ? AppTheme.primaryColor : Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _isEditing ? () => setState(() => _gender = 'w') : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _gender == 'w'
                              ? AppTheme.primaryColor.withOpacity(0.2)
                              : AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _gender == 'w' ? AppTheme.primaryColor : Colors.white10,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.female, color: _gender == 'w' ? AppTheme.primaryColor : Colors.grey),
                            const SizedBox(width: 8),
                            Text('Женский', style: TextStyle(color: _gender == 'w' ? AppTheme.primaryColor : Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Вес и рост в одной строке
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'Вес (кг)',
                      controller: _weightController,
                      enabled: _isEditing,
                      icon: Icons.monitor_weight_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildField(
                      label: 'Рост (см)',
                      controller: _heightController,
                      enabled: _isEditing,
                      icon: Icons.height,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ИМТ
              if (!_isEditing) _buildBMI(profile),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required bool enabled,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: AppTheme.surfaceColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBMI(ProfileData profile) {
    if (profile.height <= 0) return const SizedBox.shrink();

    final heightM = profile.height / 100;
    final bmi = profile.weight / (heightM * heightM);

    String category;
    Color bmiColor;
    if (bmi < 18.5) {
      category = 'Недостаточный вес';
      bmiColor = Colors.orange;
    } else if (bmi < 25) {
      category = 'Норма';
      bmiColor = AppTheme.accentGreen;
    } else if (bmi < 30) {
      category = 'Избыточный вес';
      bmiColor = Colors.orange;
    } else {
      category = 'Ожирение';
      bmiColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bmiColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.favorite, color: bmiColor),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ИМТ: ${bmi.toStringAsFixed(1)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(category, style: TextStyle(color: bmiColor, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}