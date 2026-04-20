import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'enums/user_role.dart';

part 'user_profile.g.dart';

/// Row in `public.users` (extends Supabase Auth).
@JsonSerializable()
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.role,
    required this.name,
    this.phone,
    this.avatarUrl,
    this.digitalWalletBalance = 0,
  });

  final String id;
  final UserRole role;
  final String name;
  final String? phone;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'digital_wallet_balance')
  final double digitalWalletBalance;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);

  @override
  List<Object?> get props =>
      [id, role, name, phone, avatarUrl, digitalWalletBalance];
}
