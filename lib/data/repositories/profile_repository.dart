import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileData {
  String name;
  int age;
  String gender;
  double weight;
  double height;
  Uint8List? photoBytes;

  ProfileData({
    this.name = '',
    this.age = 0,
    this.gender = 'm',
    this.weight = 0,
    this.height = 0,
    this.photoBytes,
  });
}

class ProfileNotifier extends StateNotifier<ProfileData> {
  ProfileNotifier() : super(ProfileData()) {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('profile_name') ?? '';
    final age = prefs.getInt('profile_age') ?? 0;
    final gender = prefs.getString('profile_gender') ?? 'm';
    final weight = prefs.getDouble('profile_weight') ?? 0;
    final height = prefs.getDouble('profile_height') ?? 0;

    Uint8List? photoBytes;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/profile_photo.jpg');
      if (await file.exists()) {
        photoBytes = await file.readAsBytes();
      }
    } catch (_) {}

    state = ProfileData(
      name: name,
      age: age,
      gender: gender,
      weight: weight,
      height: height,
      photoBytes: photoBytes,
    );
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', state.name);
    await prefs.setInt('profile_age', state.age);
    await prefs.setString('profile_gender', state.gender);
    await prefs.setDouble('profile_weight', state.weight);
    await prefs.setDouble('profile_height', state.height);

    // Сохраняем фото в файл
    if (state.photoBytes != null) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/profile_photo.jpg');
        await file.writeAsBytes(state.photoBytes!);
      } catch (_) {}
    }
  }

  void updateName(String name) {
    state = _copyWith(name: name);
    _saveToStorage();
  }

  void updateAge(int age) {
    state = _copyWith(age: age);
    _saveToStorage();
  }

  void updateGender(String gender) {
    state = _copyWith(gender: gender);
    _saveToStorage();
  }

  void updateWeight(double weight) {
    state = _copyWith(weight: weight);
    _saveToStorage();
  }

  void updateHeight(double height) {
    state = _copyWith(height: height);
    _saveToStorage();
  }

  void updatePhotoBytes(Uint8List? bytes) {
    state = _copyWith(photoBytes: bytes);
    _saveToStorage();
  }

  ProfileData _copyWith({
    String? name,
    int? age,
    String? gender,
    double? weight,
    double? height,
    Uint8List? photoBytes,
    bool clearPhoto = false,
  }) {
    return ProfileData(
      name: name ?? state.name,
      age: age ?? state.age,
      gender: gender ?? state.gender,
      weight: weight ?? state.weight,
      height: height ?? state.height,
      photoBytes: clearPhoto ? null : (photoBytes ?? state.photoBytes),
    );
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileData>((ref) {
  return ProfileNotifier();
});