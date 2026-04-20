import 'package:json_annotation/json_annotation.dart';

@JsonEnum(alwaysCreate: true)
enum UserRole {
  client,
  barber,
  @JsonValue('salon_admin')
  salonAdmin,
}
