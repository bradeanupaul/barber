part of 'portfolio_post.dart';

PortfolioPost _$PortfolioPostFromJson(Map<String, dynamic> json) =>
    PortfolioPost(
      id: json['id'] as String,
      barberId: json['barber_id'] as String,
      imageUrl: json['image_url'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PortfolioPostToJson(PortfolioPost instance) =>
    <String, dynamic>{
      'id': instance.id,
      'barber_id': instance.barberId,
      'image_url': instance.imageUrl,
      'description': instance.description,
      'price': instance.price,
      'tags': instance.tags,
      'created_at': instance.createdAt.toIso8601String(),
    };
