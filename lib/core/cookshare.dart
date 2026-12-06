/// Cook Share v1: turns "what I usually eat" into a plain-text menu the cook can read on WhatsApp,
/// in English, Hindi or Marathi. Only food and portions are shared, never weight, photos or targets.
enum CookLang { en, hi, mr }

extension CookLangX on CookLang {
  String get label => switch (this) {
    CookLang.en => 'English',
    CookLang.hi => 'हिन्दी',
    CookLang.mr => 'मराठी',
  };
}

class MenuLine {
  /// Names as stored: [local] is the Hinglish/local name when the food has one.
  final String name;
  final String? local;
  final String? unit;
  final double? qty;
  const MenuLine({required this.name, this.local, this.unit, this.qty});
}

class MenuSlot {
  final String name;
  final String? timeHhmm;
  final List<MenuLine> lines;
  const MenuSlot({required this.name, this.timeHhmm, required this.lines});
}

const _slotNames = <String, (String hi, String mr)>{
  'breakfast': ('नाश्ता', 'नाश्ता'),
  'mid-morning': ('सुबह का स्नैक', 'मधल्या वेळचा नाश्ता'),
  'lunch': ('दोपहर का खाना', 'दुपारचे जेवण'),
  'evening snack': ('शाम का नाश्ता', 'संध्याकाळचा नाश्ता'),
  'post-workout': ('वर्कआउट के बाद', 'वर्कआउटनंतर'),
  'dinner': ('रात का खाना', 'रात्रीचे जेवण'),
};

const _units = <String, (String hi, String mr)>{
  'katori': ('कटोरी', 'वाटी'),
  'cup': ('कप', 'कप'),
  'glass': ('गिलास', 'ग्लास'),
  'handful': ('मुट्ठी', 'मूठभर'),
  'piece': ('पीस', 'नग'),
  'plate': ('प्लेट', 'प्लेट'),
  'scoop': ('स्कूप', 'स्कूप'),
  'slice': ('स्लाइस', 'स्लाइस'),
  'tbsp': ('बड़ा चम्मच', 'मोठा चमचा'),
  'tsp': ('छोटा चम्मच', 'छोटा चमचा'),
  'cube': ('क्यूब', 'क्यूब'),
};

String slotTitle(String name, CookLang lang) {
  final t = _slotNames[name.toLowerCase()];
  if (t == null || lang == CookLang.en) return name;
  return lang == CookLang.hi ? t.$1 : t.$2;
}

String unitTitle(String unit, CookLang lang) {
  final t = _units[unit.toLowerCase()];
  if (t == null || lang == CookLang.en) return unit;
  return lang == CookLang.hi ? t.$1 : t.$2;
}

/// 0.5 → "½", 1.5 → "1½", 2 → "2", 2.3 → "2.3".
String qtyText(double q) {
  final frac = {0.25: '¼', 0.5: '½', 0.75: '¾'};
  final whole = q.floor();
  final f = q - whole;
  for (final e in frac.entries) {
    if ((f - e.key).abs() < 0.01) return whole == 0 ? e.value : '$whole${e.value}';
  }
  if (f < 0.01) return '$whole';
  if (f > 0.99) return '${whole + 1}';
  return q.toStringAsFixed(1);
}

String _hhmm12(String hhmm) {
  final p = hhmm.split(':');
  final h = int.parse(p[0]), m = int.parse(p[1]);
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}

String _line(MenuLine l, CookLang lang) {
  final food = lang == CookLang.en ? l.name : (l.local?.trim().isNotEmpty == true ? l.local!.trim() : l.name);
  final q = l.qty;
  if (q == null || q <= 0) return '• $food';
  final u = l.unit == null ? '' : ' ${unitTitle(l.unit!, lang)}';
  return '• $food — ${qtyText(q)}$u';
}

/// The WhatsApp text. *Bold* uses WhatsApp's own markup. [dateLabel] is e.g. "Mon 7 Dec".
String cookMenu({required CookLang lang, required String dateLabel, required List<MenuSlot> slots}) {
  final head = switch (lang) {
    CookLang.en => "Tomorrow's menu · $dateLabel",
    CookLang.hi => 'कल का मेन्यू · $dateLabel',
    CookLang.mr => 'उद्याचा मेनू · $dateLabel',
  };
  final out = StringBuffer('*$head*');
  for (final s in slots.where((s) => s.lines.isNotEmpty)) {
    out.write('\n\n*${slotTitle(s.name, lang)}*');
    if (s.timeHhmm != null) out.write(' (${_hhmm12(s.timeHhmm!)})');
    for (final l in s.lines) {
      out.write('\n${_line(l, lang)}');
    }
  }
  return out.toString();
}
