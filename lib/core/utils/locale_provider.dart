import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (!_isSupportedLocale(locale)) return;
    _locale = locale;
    notifyListeners();
  }

  bool _isSupportedLocale(Locale locale) {
    return ['en', 'de', 'tr'].contains(locale.languageCode);
  }

  void clearLocale() {
    _locale = const Locale('en');
    notifyListeners();
  }
}
