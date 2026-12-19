import '../../../auth/domain/entities/user_role.dart';

/// Kind of provider. Matches the Postgres `provider_type` enum (snake_case values).
enum ProviderType {
  ngo('ngo'),
  trust('trust'),
  soupKitchen('soup_kitchen'),
  bakery('bakery'),
  mart('mart'),
  foodChain('food_chain'),
  hotel('hotel'),
  other('other');

  const ProviderType(this.dbValue);
  final String dbValue;

  static ProviderType fromDb(String? v) => ProviderType.values.firstWhere((t) => t.dbValue == v, orElse: () => ProviderType.other);

  /// Types offered at registration for each provider role.
  static List<ProviderType> forRole(UserRole role) => switch (role) {
        UserRole.organization => const [ngo, trust, soupKitchen, other],
        UserRole.business => const [bakery, mart, foodChain, hotel, other],
        _ => const [],
      };
}
