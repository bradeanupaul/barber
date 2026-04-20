part of 'user_profile.dart';

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => UserProfile(
      id: json['id'] as String,
      role: $enumDecode(_$UserRoleEnumMap, json['role']),
      name: json['name'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      digitalWalletBalance:
          (json['digital_wallet_balance'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': _$UserRoleEnumMap[instance.role]!,
      'name': instance.name,
      'phone': instance.phone,
      'avatar_url': instance.avatarUrl,
      'digital_wallet_balance': instance.digitalWalletBalance,
    };

const _$UserRoleEnumMap = {
  UserRole.client: 'client',
  UserRole.barber: 'barber',
  UserRole.salonAdmin: 'salon_admin',
};
