import 'package:flutter/material.dart';

const List<IconData> avatarOptions = [
  Icons.person,
  Icons.face,
  Icons.face_2,
  Icons.face_3,
  Icons.face_4,
  Icons.face_5,
  Icons.face_6,
  Icons.emoji_emotions,
  Icons.pets,
];

IconData avatarIconFor(int index) {
  if (index < 0 || index >= avatarOptions.length) return Icons.person;
  return avatarOptions[index];
}