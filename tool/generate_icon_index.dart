// Regenerates skills/sdga-design-system/references/icons.md, a greppable
// index of every `SDGAIconsStroke` / `SDGAIconsSolid` constant in the
// sdga_icons package this repo resolves to.
//
// Run from the repo root after `flutter pub get`:
//
//   dart run tool/generate_icon_index.dart

import 'dart:convert';
import 'dart:io';

const _outputPath = 'skills/sdga-design-system/references/icons.md';

/// Notes appended to an icon's line, keyed by its constant name.
const Map<String, String> _notes = {
  'riyalCircular': '(an icon, not the currency sign: use SDGAAmount)',
  'riyalSquare': '(an icon, not the currency sign: use SDGAAmount)',
};

/// Upstream keywords kept per icon, after dropping words already in the name.
const _maxKeywords = 8;

/// Extra search words for common app concepts, keyed by a word of the icon
/// name. Keeps greps like "trash" or "profile" working when DGA named the icon
/// differently.
const Map<String, List<String>> _synonyms = {
  'location': ['map', 'pin', 'branch', 'place', 'address'],
  'pin': ['location', 'map', 'place'],
  'maps': ['location', 'place'],
  'user': ['person', 'profile', 'account', 'member'],
  'account': ['user', 'profile', 'person'],
  'profile': ['user', 'person', 'account'],
  'calendar': ['date', 'appointment', 'schedule', 'booking'],
  'appointment': ['calendar', 'date', 'booking'],
  'notification': ['bell', 'alert', 'reminder'],
  'bell': ['notification', 'alert'],
  'alert': ['warning', 'notification', 'error'],
  'delete': ['trash', 'remove', 'bin'],
  'trash': ['delete', 'remove', 'bin'],
  'remove': ['delete', 'minus'],
  'setting': ['settings', 'gear', 'cog', 'preferences'],
  'settings': ['gear', 'cog', 'preferences'],
  'search': ['magnifier', 'find', 'lookup'],
  'home': ['house', 'main', 'dashboard'],
  'logout': ['signout', 'exit', 'leave'],
  'login': ['signin', 'enter'],
  'document': ['file', 'attachment', 'paper'],
  'file': ['document', 'attachment', 'upload'],
  'attachment': ['file', 'document', 'paperclip', 'upload'],
  'upload': ['file', 'attachment'],
  'download': ['save', 'export'],
  'call': ['phone', 'mobile'],
  'phone': ['call', 'mobile', 'telephone'],
  'smart': ['mobile', 'phone'],
  'mail': ['email', 'envelope', 'message', 'inbox'],
  'message': ['chat', 'sms', 'conversation'],
  'chat': ['message', 'conversation', 'comment'],
  'money': ['payment', 'cash', 'riyal', 'currency'],
  'wallet': ['payment', 'money', 'riyal'],
  'payment': ['money', 'pay', 'riyal'],
  'credit': ['card', 'payment', 'bank'],
  'saudi': ['ksa', 'kingdom', 'national'],
  'riyal': ['money', 'currency', 'sar', 'payment'],
  'id': ['identity', 'card', 'national'],
  'identity': ['id', 'card'],
  'card': ['id', 'identity'],
  'lock': ['password', 'security', 'secure', 'private'],
  'key': ['password', 'access'],
  'shield': ['security', 'protection', 'secure'],
  'eye': ['view', 'show', 'visible', 'password'],
  'view': ['eye', 'show'],
  'edit': ['pencil', 'modify', 'write'],
  'pencil': ['edit', 'write'],
  'add': ['plus', 'create', 'new'],
  'plus': ['add', 'create', 'new'],
  'cancel': ['close', 'x', 'dismiss'],
  'tick': ['check', 'checkmark', 'done', 'success'],
  'checkmark': ['check', 'tick', 'done'],
  'information': ['info', 'details', 'about'],
  'help': ['question', 'support', 'faq'],
  'filter': ['funnel', 'refine'],
  'sorting': ['sort', 'order'],
  'menu': ['hamburger', 'drawer', 'more'],
  'share': ['send', 'forward'],
  'favourite': ['favorite', 'heart', 'like'],
  'star': ['rating', 'favorite', 'rate'],
  'clock': ['time', 'history', 'hour'],
  'time': ['clock', 'hour'],
  'image': ['photo', 'picture', 'gallery'],
  'camera': ['photo', 'picture', 'capture'],
  'building': ['office', 'company', 'ministry', 'government'],
  'mosque': ['islam', 'prayer'],
  'car': ['vehicle', 'transport'],
  'globe': ['world', 'language', 'web', 'international'],
  'language': ['translate', 'globe'],
  'customer': ['support', 'service', 'help'],
  'headset': ['support', 'customer', 'service'],
  'qr': ['code', 'scan', 'barcode'],
  'scan': ['qr', 'barcode'],
  'refresh': ['reload', 'sync', 'update'],
  'link': ['url', 'chain', 'hyperlink'],
  'copy': ['duplicate', 'clipboard'],
  'printer': ['print'],
  'moon': ['dark', 'night', 'theme'],
  'sun': ['light', 'day', 'theme'],
  'fingerprint': ['biometric', 'touchid'],
  'face': ['biometric', 'faceid'],
  'cart': ['basket', 'shopping', 'checkout'],
  'bag': ['shopping', 'basket'],
  'arrow': ['direction', 'chevron'],
  'more': ['ellipsis', 'dots', 'overflow'],
};

/// Words that add nothing to a search.
const Set<String> _stopWords = {
  'icon', 'icons', 'a', 'an', 'the', 'of', 'and', 'or', 'with', 'for', 'to', //
  'in', 'on', 'symbol',
};

/// Upstream keyword strings that are known copy-paste errors in the DGA
/// library and would make unrelated icons match (every Saudi Culture icon is
/// tagged as a diagonal arrow in sdga_icons 1.1.0).
const Set<String> _bogusKeywords = {
  'lower right direction arrow, Diagonal descent arrow.',
};

final class _Icon {
  _Icon(this.dartName, this.category, this.keywords, {required this.mirrored});

  final String dartName;
  final String category;
  final List<String> keywords;
  final bool mirrored;
}

void main() {
  final root = _sdgaIconsRoot();
  final version = _packageVersion(root);
  final stroke = _parse(File('${root.path}/lib/src/sdga_icons_stroke.dart'));
  final solid = _parse(File('${root.path}/lib/src/sdga_icons_solid.dart'));

  final strokeNames = stroke.keys.toSet();
  final solidNames = solid.keys.toSet();
  final all = {...solid, ...stroke};

  final byCategory = <String, List<_Icon>>{};
  for (final icon in all.values) {
    byCategory.putIfAbsent(icon.category, () => []).add(icon);
  }
  final categories = byCategory.keys.toList()..sort();
  final sameNames =
      strokeNames.length == solidNames.length &&
      strokeNames.containsAll(solidNames);

  final out = StringBuffer()
    ..writeln('# Icon index (sdga_icons $version)')
    ..writeln()
    ..writeln(
      '<!-- GENERATED by tool/generate_icon_index.dart. '
      'Do not edit by hand. -->',
    )
    ..writeln()
    ..writeln(
      'Every icon constant in `package:sdga_icons`, '
      '${all.length} icons in ${categories.length} DGA categories. '
      'Use this file to confirm a name before writing it; a guessed name '
      'is a compile error.',
    )
    ..writeln()
    ..writeln(
      '- **Search it, don\'t read it.** Grep this file for a concept '
      '(`grep -i "trash" icons.md`). Each line is '
      '`constantName [RTL] - words of the name; DGA keywords; synonyms`, '
      'so grep for a plain English word, not a guessed constant.',
    )
    ..writeln(
      '- **Names** are lowerCamelCase, mostly with a two-digit variant '
      'suffix (`home01`, `mapsLocation01`, `delete02`). Variants are '
      'different drawings of the same idea; `01` is a safe default. Names '
      'that start with a digit in DGA are spelled out (`1st-bracket` is '
      '`firstBracket`).',
    )
    ..writeln(
      sameNames
          ? '- **Stroke and Solid** have exactly the same names: '
                '`SDGAIconsStroke.home01` and `SDGAIconsSolid.home01` both exist. '
                'Use Stroke by default and Solid for selected/active states.'
          : '- **Stroke and Solid** mostly share names. Lines marked '
                '`[stroke only]` or `[solid only]` exist in one class only.',
    )
    ..writeln(
      '- **Right-to-left:** icons marked `[RTL]` are declared with '
      '`matchTextDirection: true` and mirror automatically in Arabic. Use '
      '`arrowLeft01` for "back" and `arrowRight01` for "forward/next"; '
      'never pick left/right from `Directionality` yourself, or they flip '
      'twice. Unmarked icons (map turns, gestures, `textAlignLeft`, media '
      'controls) never mirror.',
    )
    ..writeln(
      '- **Remove old manual flips:** since sdga_icons 1.2.0 the enter/exit '
      'icons (`login*`, `logout01`-`logout03`, `logoutCircle*`, '
      '`logoutSquare*`), `fileExport`/`fileImport`, '
      '`folderExport`/`folderImport`, the incoming/outgoing call and '
      'message icons, `checkList`, `menu02`, `menu05`, `menu11` and '
      '`deletePutBack` are marked `[RTL]` too. Delete any '
      '`Transform.flip` you added around them, or they flip twice. '
      '(`logout04` is a power symbol and `logout05` points up, so they '
      'never flip.)',
    )
    ..writeln(
      '- Usage: `const Icon(SDGAIconsStroke.home01)` with '
      '`import \'package:sdga_icons/sdga_icons.dart\';`.',
    )
    ..writeln()
    ..writeln(
      'Categories: ${categories.map((c) {
        return '$c (${byCategory[c]!.length})';
      }).join(', ')}.',
    );

  for (final category in categories) {
    final icons = byCategory[category]!
      ..sort((a, b) => a.dartName.compareTo(b.dartName));
    out
      ..writeln()
      ..writeln('## $category')
      ..writeln();
    for (final icon in icons) {
      out.writeln(
        _line(
          icon,
          strokeOnly: !solidNames.contains(icon.dartName),
          solidOnly: !strokeNames.contains(icon.dartName),
        ),
      );
    }
  }

  File(_outputPath).writeAsStringSync(out.toString());
  stdout.writeln(
    'Wrote ${all.length} icons in ${categories.length} '
    'categories to $_outputPath',
  );
}

String _line(_Icon icon, {required bool strokeOnly, required bool solidOnly}) {
  final nameWords = _splitCamel(icon.dartName);
  final seen = {...nameWords};

  final keywords = <String>[];
  for (final word in icon.keywords) {
    if (keywords.length >= _maxKeywords) break;
    if (seen.add(word)) keywords.add(word);
  }

  final synonyms = <String>[];
  for (final word in nameWords) {
    for (final synonym in _synonyms[word] ?? const <String>[]) {
      if (seen.add(synonym)) synonyms.add(synonym);
    }
  }

  final flags = [
    if (icon.mirrored) '[RTL]',
    if (strokeOnly) '[stroke only]',
    if (solidOnly) '[solid only]',
  ];
  return [
    icon.dartName,
    ...flags,
    '-',
    nameWords.join(' '),
    if (keywords.isNotEmpty) '; ${keywords.join(' ')}',
    if (synonyms.isNotEmpty) '; ${synonyms.join(' ')}',
    ?_notes[icon.dartName],
  ].join(' ').replaceAll(' ;', ';');
}

/// `mapsLocation01` -> [maps, location]. Digits are dropped.
List<String> _splitCamel(String name) =>
    RegExp(r'[A-Z]?[a-z]+|[A-Z]+(?![a-z])')
        .allMatches(name)
        .map((m) => m[0]!.toLowerCase())
        .where((w) => !_stopWords.contains(w))
        .toList();

final _iconDecl = RegExp(r'^\s*static const IconData (\w+) =');
final _categoryDoc = RegExp(r'^\s*/// Category: (.*?)\.(?: Keywords: (.*))?$');

Map<String, _Icon> _parse(File file) {
  final icons = <String, _Icon>{};
  var category = 'Uncategorized';
  var keywords = <String>[];
  var mirrored = false;

  for (final line in file.readAsLinesSync()) {
    final categoryMatch = _categoryDoc.firstMatch(line);
    if (categoryMatch != null) {
      category = categoryMatch[1]!;
      final raw = categoryMatch[2] ?? '';
      keywords = _bogusKeywords.contains(raw) ? [] : _keywordWords(raw);
      continue;
    }
    if (line.contains('/// Mirrored in right-to-left text')) {
      mirrored = true;
      continue;
    }
    final declMatch = _iconDecl.firstMatch(line);
    if (declMatch != null) {
      final name = declMatch[1]!;
      icons[name] = _Icon(name, category, keywords, mirrored: mirrored);
      category = 'Uncategorized';
      keywords = [];
      mirrored = false;
    }
  }
  if (icons.isEmpty) {
    throw StateError('No icon constants found in ${file.path}');
  }
  return icons;
}

/// "left-arrow, go back, back navigation symbol." -> [left, arrow, go, back,
/// navigation], de-duplicated, in order.
List<String> _keywordWords(String keywords) {
  final words = <String>{};
  for (final match in RegExp(r'[a-z0-9]+').allMatches(keywords.toLowerCase())) {
    final word = match[0]!;
    if (word.length > 1 && !_stopWords.contains(word)) words.add(word);
  }
  return words.toList();
}

/// Finds the resolved sdga_icons package through .dart_tool/package_config.json.
Directory _sdgaIconsRoot() {
  final configFile = File('.dart_tool/package_config.json');
  if (!configFile.existsSync()) {
    stderr.writeln('Run `flutter pub get` from the repo root first.');
    exit(1);
  }
  final config = jsonDecode(configFile.readAsStringSync()) as Map;
  final packages = (config['packages'] as List).cast<Map>();
  final entry = packages.firstWhere(
    (p) => p['name'] == 'sdga_icons',
    orElse: () => throw StateError('sdga_icons is not a dependency'),
  );
  final rootUri = configFile.absolute.uri.resolve(entry['rootUri'] as String);
  return Directory.fromUri(rootUri);
}

String _packageVersion(Directory root) {
  final pubspec = File('${root.path}/pubspec.yaml').readAsLinesSync();
  final line = pubspec.firstWhere(
    (l) => l.startsWith('version:'),
    orElse: () => 'version: unknown',
  );
  return line.substring('version:'.length).trim();
}
