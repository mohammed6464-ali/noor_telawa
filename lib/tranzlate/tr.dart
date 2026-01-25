import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';

String tr(BuildContext context, String en, String ar) {
  final provider = context.watch<LanguageProvider>();
  return provider.isArabic ? ar : en;
}
