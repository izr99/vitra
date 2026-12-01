import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../storage/app_storage.dart';

/// Preferencia de tema.
enum ThemePreference { system, light, dark }

/// Entrada de archivo reciente.
class RecentEntry {
  RecentEntry({
    required this.path,
    required this.title,
    this.lastPage = 1,
    this.lastOpenedAtMs = 0,
  });

  final String path;
  final String title;
  int lastPage;
  int lastOpenedAtMs;

  Map<String, dynamic> toJson() => {
        'path': path,
        'title': title,
        'lastPage': lastPage,
        'lastOpenedAt': lastOpenedAtMs,
      };

  static RecentEntry fromJson(Map<String, dynamic> json) => RecentEntry(
        path: json['path'] as String? ?? '',
        title: json['title'] as String? ?? '',
        lastPage: json['lastPage'] as int? ?? 1,
        lastOpenedAtMs: json['lastOpenedAt'] as int? ?? 0,
      );
}

/// Estado global de la aplicación: tema, idioma, modo noche y recientes.
class AppState extends ChangeNotifier {
  AppState({required this.storage});

  final AppStorage storage;

  ThemePreference _themePreference = ThemePreference.system;
  String? _languageCode; // null = sistema
  bool _nightReading = false;
  List<RecentEntry> _recents = [];
  Timer? _saveDebounce;

  static const int maxRecents = 24;

  ThemePreference get themePreference => _themePreference;
  String? get languageCode => _languageCode;
  bool get nightReading => _nightReading;
  List<RecentEntry> get recents => List.unmodifiable(_recents);

  ThemeMode get themeMode => switch (_themePreference) {
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
        ThemePreference.system => ThemeMode.system,
      };

  Locale? get locale =>
      _languageCode == null ? null : Locale(_languageCode!);

  Future<void> load() async {
    final settings = storage.readJson('settings.json');
    if (settings != null) {
      _themePreference = ThemePreference.values.asNameMap()[
              settings['theme'] as String?] ??
          ThemePreference.system;
      final lang = settings['language'] as String?;
      _languageCode = (lang == null || lang == 'system') ? null : lang;
      _nightReading = settings['nightReading'] as bool? ?? false;
    }
    final recentsFile = storage.readJson('recents.json');
    if (recentsFile != null) {
      final list = recentsFile['items'] as List<dynamic>? ?? [];
      _recents = list
          .whereType<Map<String, dynamic>>()
          .map(RecentEntry.fromJson)
          .where((r) => r.path.isNotEmpty)
          .toList();
    }
    notifyListeners();
  }

  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 300), () {
      storage.writeJsonAtomic('settings.json', {
        'theme': _themePreference.name,
        'language': _languageCode ?? 'system',
        'nightReading': _nightReading,
      });
      storage.writeJsonAtomic('recents.json', {
        'items': _recents.map((r) => r.toJson()).toList(),
      });
    });
  }

  void setThemePreference(ThemePreference preference) {
    if (_themePreference == preference) return;
    _themePreference = preference;
    notifyListeners();
    _scheduleSave();
  }

  /// `null` = seguir el idioma del sistema.
  void setLanguage(String? code) {
    if (_languageCode == code) return;
    _languageCode = code;
    notifyListeners();
    _scheduleSave();
  }

  void setNightReading(bool enabled) {
    if (_nightReading == enabled) return;
    _nightReading = enabled;
    notifyListeners();
    _scheduleSave();
  }

  /// Registra/actualiza un archivo reciente. Devuelve la última página conocida.
  int addRecent(String path) {
    final normalized = File(path).absolute.path;
    final existing = _recents.where((r) => r.path == normalized).toList();
    int lastPage = 1;
    if (existing.isNotEmpty) {
      lastPage = existing.first.lastPage;
      _recents.remove(existing.first);
    }
    _recents.insert(
      0,
      RecentEntry(
        path: normalized,
        title: normalized.split(Platform.pathSeparator).last,
        lastPage: lastPage,
        lastOpenedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (_recents.length > maxRecents) {
      _recents = _recents.sublist(0, maxRecents);
    }
    notifyListeners();
    _scheduleSave();
    return lastPage;
  }

  void updateRecentPage(String path, int page) {
    final normalized = File(path).absolute.path;
    final idx = _recents.indexWhere((r) => r.path == normalized);
    if (idx == -1) return;
    if (_recents[idx].lastPage == page) return;
    _recents[idx].lastPage = page;
    _scheduleSave();
  }

  void removeRecent(String path) {
    final normalized = File(path).absolute.path;
    _recents.removeWhere((r) => r.path == normalized);
    notifyListeners();
    _scheduleSave();
  }

  /// Última página recordada para un archivo (o 1).
  int lastPageFor(String path) {
    final normalized = File(path).absolute.path;
    return _recents
        .where((r) => r.path == normalized)
        .map((r) => r.lastPage)
        .firstWhere((_) => true, orElse: () => 1);
  }

  static String? localizedLanguageName(String? code, AppLocalizations l10n) {
    switch (code) {
      case null:
        return l10n.languageSystem;
      case 'es':
        return l10n.languageSpanish;
      case 'en':
        return l10n.languageEnglish;
    }
    return code;
  }
}
