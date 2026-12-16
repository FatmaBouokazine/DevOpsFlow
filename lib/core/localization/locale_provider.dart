import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/theme_provider.dart';

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return prefs.getLocale();
  }

  Future<void> setLocale(String langCode) async {
    state = Locale(langCode);
    final prefs = ref.read(preferencesServiceProvider);
    await prefs.setLocale(langCode);
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
