import 'package:json_annotation/json_annotation.dart';

@JsonEnum(alwaysCreate: true)
enum VirtualConsultStatus {
  draft,
  open,
  matched,
  @JsonValue('in_progress')
  inProgress,
  completed,
  cancelled,
}
