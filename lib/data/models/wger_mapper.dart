/// Turns wger records into the app's Exercise model.
library;

import '../../domain/entities/exercise.dart';
import 'wger_models.dart';

/// wger's id for English.
const wgerEnglish = 2;

extension WgerExerciseInfoMapper on WgerExerciseInfo {
  /// Our Exercise, or null when the record has no English name.
  Exercise? toEntity() {
    final english = translations
        .where((t) => t.language == wgerEnglish)
        .firstOrNull;
    final name = english?.name.trim() ?? '';
    if (english == null || name.isEmpty) return null;
    final picture =
        images.where((i) => i.isMain).firstOrNull ?? images.firstOrNull;
    final author = licenseAuthor;
    final licence = license?.shortName;
    return Exercise(
      id: '$id',
      name: name,
      category: category.name,
      equipment: [
        for (final e in equipment)
          e.name.startsWith('none') ? 'Bodyweight' : e.name,
      ],
      // Main muscles first, then secondary ones, each name once.
      muscles: <String>{
        for (final m in [...muscles, ...musclesSecondary])
          (m.nameEn ?? '').isEmpty ? m.name : m.nameEn!,
      }.toList(),
      description: stripHtml(english.description ?? ''),
      imageUrl: picture?.image,
      source: [
        'From the wger open exercise database (wger.de/exercise/$id).',
        if (licence != null) 'Licence: $licence.',
        if (author != null && author.isNotEmpty) 'Author: $author.',
      ].join(' '),
    );
  }
}

/// wger descriptions are HTML. Keeps the text, one list item per line.
String stripHtml(String html) => html
    .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n• ')
    .replaceAll(
      RegExp(r'</(p|li|ol|ul)>|<br\s*/?>', caseSensitive: false),
      '\n',
    )
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .replaceAll(RegExp(r'\n\s*\n+'), '\n')
    .trim();
