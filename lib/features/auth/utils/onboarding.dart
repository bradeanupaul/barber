/// Reads Supabase Auth user metadata set after role onboarding.
bool isOnboardingComplete(Map<String, dynamic>? metadata) {
  if (metadata == null) return false;
  final v = metadata['onboarding_complete'];
  return v == true || v == 'true';
}
