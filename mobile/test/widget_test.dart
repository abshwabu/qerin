import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/core/theme/app_colors.dart';

void main() {
  test('AppColors defines Hifz Companion palette', () {
    expect(AppColors.deepForest, const Color(0xFF173F3A));
    expect(AppColors.warmSand, const Color(0xFFE8D5B0));
    expect(AppColors.offWhite, const Color(0xFFF8F6F0));
  });
}
