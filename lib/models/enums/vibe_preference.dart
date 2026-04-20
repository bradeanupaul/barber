import 'package:json_annotation/json_annotation.dart';

@JsonEnum(alwaysCreate: true)
enum VibePreference {
  silent,
  chatty,
  music,
}
