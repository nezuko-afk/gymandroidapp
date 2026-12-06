import 'dart:convert';

import 'nutrition.dart';

/// One food in a saved meal, with the portion and macros it had when saved.
class TemplateItem {
  final String foodId, foodName;
  final String? unit;
  final double? qty;
  final double grams, kcal, protein, carbs, fat;
  const TemplateItem({
    required this.foodId,
    required this.foodName,
    required this.unit,
    required this.qty,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  Map<String, dynamic> toJson() => {
    'food_id': foodId,
    'food_name': foodName,
    'unit': unit,
    'qty': qty,
    'grams': grams,
    'kcal': kcal,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
  };

  factory TemplateItem.fromJson(Map<String, dynamic> j) => TemplateItem(
    foodId: '${j['food_id']}',
    foodName: '${j['food_name']}',
    unit: j['unit'] as String?,
    qty: j['qty'] == null ? null : asDouble(j['qty']),
    grams: asDouble(j['grams']),
    kcal: asDouble(j['kcal']),
    protein: asDouble(j['protein']),
    carbs: asDouble(j['carbs']),
    fat: asDouble(j['fat']),
  );
}

String encodeItems(List<TemplateItem> items) => jsonEncode([for (final i in items) i.toJson()]);

List<TemplateItem> decodeItems(String json) => [
  for (final j in (jsonDecode(json) as List).cast<Map<String, dynamic>>()) TemplateItem.fromJson(j),
];
