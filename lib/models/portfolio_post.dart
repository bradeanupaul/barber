import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'portfolio_post.g.dart';

/// Book the Look feed item.
@JsonSerializable()
class PortfolioPost extends Equatable {
  const PortfolioPost({
    required this.id,
    required this.barberId,
    required this.imageUrl,
    this.description,
    this.price,
    this.tags = const [],
    required this.createdAt,
  });

  final String id;
  @JsonKey(name: 'barber_id')
  final String barberId;
  @JsonKey(name: 'image_url')
  final String imageUrl;
  final String? description;
  final double? price;
  final List<String> tags;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  factory PortfolioPost.fromJson(Map<String, dynamic> json) =>
      _$PortfolioPostFromJson(json);

  Map<String, dynamic> toJson() => _$PortfolioPostToJson(this);

  @override
  List<Object?> get props =>
      [id, barberId, imageUrl, description, price, tags, createdAt];
}
