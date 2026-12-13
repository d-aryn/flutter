import '../../core/api/json_read.dart';

/// Open Library's nested `{"type": "/type/text", "value": "…"}` object —
/// used for `description` and for `created`.
class TypedValue {
  const TypedValue({required this.type, required this.value});

  final String type;
  final String value;

  factory TypedValue.fromJson(Map<String, dynamic> json) => TypedValue(
    type: json.req<String>('type'),
    value: json.req<String>('value'),
  );

  Map<String, dynamic> toJson() => {'type': type, 'value': value};
}
