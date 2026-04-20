-- Run if users signed up BEFORE public.users + trigger existed.
-- Safe to run multiple times (ON CONFLICT DO NOTHING).

INSERT INTO public.users (id, role, name, phone, avatar_url, digital_wallet_balance)
SELECT
  au.id,
  'client'::public.user_role,
  COALESCE(au.raw_user_meta_data ->> 'name', ''),
  COALESCE(au.raw_user_meta_data ->> 'phone', au.phone),
  au.raw_user_meta_data ->> 'avatar_url',
  0
FROM auth.users au
WHERE NOT EXISTS (SELECT 1 FROM public.users u WHERE u.id = au.id)
ON CONFLICT (id) DO NOTHING;
