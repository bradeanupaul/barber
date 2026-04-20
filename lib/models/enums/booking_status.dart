import 'package:json_annotation/json_annotation.dart';

@JsonEnum(alwaysCreate: true)
enum BookingStatus {
  pending,
  confirmed,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
  @JsonValue('no_show')
  noShow,
}
