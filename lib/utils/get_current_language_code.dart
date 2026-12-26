import 'dart:io';

import 'package:anx_reader/config/shared_preference_provider.dart';
import 'package:anx_reader/enums/lang_list.dart';
import 'package:anx_reader/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

@visibleForTesting
String Function()? debugCurrentLanguageCodeOverride;

/// Normalizes a raw locale string (e.g. `zh_CN.UTF-8`, `zh-Hans-CN`, `ja_JP`,
/// `C`) into a canonical language code matching [LangListEnum].
String normalizeLocaleToLangCode(String rawLocale) {
  final stripped = rawLocale.trim().split(RegExp(r'[.@]')).first;
  final normalized = stripped.replaceAll('-', '_').toLowerCase();
  if (normalized.isEmpty ||
      normalized == 'c' ||
      normalized == 'posix' ||
      normalized == 'und') {
    return 'en';
  }
  if (normalized == 'zh_tw' ||
      normalized == 'zh_hk' ||
      normalized == 'zh_mo' ||
      normalized.startsWith('zh_hant') ||
      normalized.startsWith('zh_tw_') ||
      normalized.startsWith('zh_hk_') ||
      normalized.startsWith('zh_mo_')) {
    return 'zh-TW';
  }
  if (normalized == 'zh' || normalized.startsWith('zh_')) {
    return 'zh-CN';
  }
  if (normalized == 'nb' ||
      normalized.startsWith('nb_') ||
      normalized == 'no' ||
      normalized.startsWith('no_')) {
    return 'nb';
  }
  if (normalized == 'crh_latn') {
    return 'crh-Latn';
  }
  return normalized.split('_').first;
}

String getCurrentLanguageCode() {
  if (debugCurrentLanguageCodeOverride != null) {
    return normalizeLocaleToLangCode(debugCurrentLanguageCodeOverride!());
  }

  String? rawLocale;
  try {
    rawLocale = Prefs().locale?.toLanguageTag();
  } catch (_) {
    rawLocale = null;
  }

  if (rawLocale == null || rawLocale.trim().isEmpty) {
    try {
      final context = navigatorKey.currentContext;
      if (context != null) {
        rawLocale = Localizations.maybeLocaleOf(context)?.toLanguageTag();
      }
    } catch (_) {
      rawLocale = null;
    }
  }

  if (rawLocale == null || rawLocale.trim().isEmpty) {
    final platformLocale = Platform.localeName.trim();
    final lowerPlatform = platformLocale.toLowerCase();
    final isPosixFallback = lowerPlatform.isEmpty ||
        lowerPlatform == 'c' ||
        lowerPlatform.startsWith('c.') ||
        lowerPlatform == 'posix' ||
        lowerPlatform.startsWith('posix.');
    if (!isPosixFallback) {
      rawLocale = platformLocale;
    } else {
      try {
        rawLocale = PlatformDispatcher.instance.locale.toLanguageTag();
      } catch (_) {
        rawLocale = 'en';
      }
    }
  }

  return normalizeLocaleToLangCode(rawLocale);
}

/// Resolves [LangListEnum.auto] to the current UI language setting so
/// target language always follows the app UI language.
LangListEnum resolveEffectiveTargetLang(LangListEnum lang) {
  if (lang == LangListEnum.auto) {
    final resolved = getLang(getCurrentLanguageCode());
    return resolved == LangListEnum.auto ? LangListEnum.english : resolved;
  }
  return lang;
}
