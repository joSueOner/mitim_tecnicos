import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  const AppTextStyles._();

  static const String _family = 'DMSans';

  static const TextStyle greeting = TextStyle(
    fontFamily: _family,
    color: AppColors.white,
    fontSize: 26,
    fontWeight: FontWeight.w300,
    height: 1.1,
  );

  static const TextStyle onlineLabel = TextStyle(
    fontFamily: _family,
    color: AppColors.textMuted,
    fontSize: 10.39,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: _family,
    color: AppColors.primary,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle segment = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle helpButton = TextStyle(
    fontFamily: _family,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle navLabel = TextStyle(
    fontFamily: _family,
    color: AppColors.white,
    fontSize: 10,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: _family,
    color: AppColors.white,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1,
  );

  static const TextStyle clientCaption = TextStyle(
    fontFamily: _family,
    color: AppColors.textMuted,
    fontSize: 9.6,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle clientName = TextStyle(
    fontFamily: _family,
    color: AppColors.textDark,
    fontSize: 20.16,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: _family,
    color: AppColors.textMuted,
    fontSize: 8.32,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle cardLabel = TextStyle(
    fontFamily: _family,
    color: AppColors.labelBlue,
    fontSize: 12.68,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle place = TextStyle(
    fontFamily: _family,
    color: AppColors.textDark,
    fontSize: 12.34,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle action = TextStyle(
    fontFamily: _family,
    fontSize: 12.68,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle emptyState = TextStyle(
    fontFamily: _family,
    color: AppColors.textMuted,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
}
