-- Barber app — initial schema for Supabase (PostgreSQL)
-- Run in SQL Editor or: supabase db push / migration tooling

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
DO $$ BEGIN
  CREATE TYPE public.user_role AS ENUM ('client', 'barber', 'salon_admin');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.vibe_preference AS ENUM ('silent', 'chatty', 'music');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.booking_status AS ENUM (
    'pending',
    'confirmed',
    'in_progress',
    'completed',
    'cancelled',
    'no_show'
  );
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.virtual_consult_status AS ENUM (
    'draft',
    'open',
    'matched',
    'in_progress',
    'completed',
    'cancelled'
  );
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  role public.user_role NOT NULL DEFAULT 'client',
  name TEXT NOT NULL DEFAULT '',
  phone TEXT,
  avatar_url TEXT,
  digital_wallet_balance NUMERIC(12, 2) NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  address TEXT,
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS public.barbers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  org_id UUID NOT NULL REFERENCES public.organizations (id) ON DELETE CASCADE,
  bio TEXT,
  rating NUMERIC(3, 2),
  UNIQUE (user_id, org_id)
);

CREATE TABLE IF NOT EXISTS public.portfolio_posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  barber_id UUID NOT NULL REFERENCES public.barbers (id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  description TEXT,
  price NUMERIC(10, 2),
  tags TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.services (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES public.organizations (id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
  default_price NUMERIC(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS public.bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  barber_id UUID NOT NULL REFERENCES public.barbers (id) ON DELETE CASCADE,
  service_id UUID NOT NULL REFERENCES public.services (id) ON DELETE RESTRICT,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  status public.booking_status NOT NULL DEFAULT 'pending',
  vibe_preference public.vibe_preference NOT NULL DEFAULT 'chatty',
  is_squad_booking BOOLEAN NOT NULL DEFAULT FALSE,
  squad_members_count INTEGER NOT NULL DEFAULT 0 CHECK (squad_members_count >= 0),
  CONSTRAINT bookings_time_order CHECK (end_time > start_time)
);

CREATE TABLE IF NOT EXISTS public.virtual_consults (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID NOT NULL REFERENCES public.users (id) ON DELETE CASCADE,
  current_look_image_url TEXT,
  desired_look_image_url TEXT,
  budget NUMERIC(12, 2),
  description TEXT,
  status public.virtual_consult_status NOT NULL DEFAULT 'open'
);

-- Salon-posted chairs (WeWork / B2B). Barbers book via [chair_rentals].
CREATE TABLE IF NOT EXISTS public.chair_listings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES public.organizations (id) ON DELETE CASCADE,
  title TEXT NOT NULL DEFAULT 'Chair',
  hourly_rate NUMERIC(10, 2) NOT NULL CHECK (hourly_rate >= 0),
  daily_rate NUMERIC(10, 2) NOT NULL CHECK (daily_rate >= 0),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.chair_rentals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id UUID NOT NULL REFERENCES public.chair_listings (id) ON DELETE CASCADE,
  renter_barber_id UUID NOT NULL REFERENCES public.barbers (id) ON DELETE CASCADE,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  rate_type TEXT NOT NULL CHECK (rate_type IN ('hourly', 'daily')),
  total_price NUMERIC(10, 2) NOT NULL CHECK (total_price >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chair_rentals_date_order CHECK (end_date >= start_date)
);

-- Premium same-day availability broadcast (Flash Drop).
CREATE TABLE IF NOT EXISTS public.flash_drops (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  barber_id UUID NOT NULL REFERENCES public.barbers (id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  premium_price NUMERIC(10, 2) NOT NULL CHECK (premium_price >= 0),
  message TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT flash_drops_time_order CHECK (end_time > start_time)
);

-- ---------------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_organizations_owner_id ON public.organizations (owner_id);
CREATE INDEX IF NOT EXISTS idx_barbers_org_id ON public.barbers (org_id);
CREATE INDEX IF NOT EXISTS idx_barbers_user_id ON public.barbers (user_id);
CREATE INDEX IF NOT EXISTS idx_portfolio_posts_barber_id ON public.portfolio_posts (barber_id);
CREATE INDEX IF NOT EXISTS idx_portfolio_posts_created_at ON public.portfolio_posts (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_services_org_id ON public.services (org_id);
CREATE INDEX IF NOT EXISTS idx_bookings_client_id ON public.bookings (client_id);
CREATE INDEX IF NOT EXISTS idx_bookings_barber_id ON public.bookings (barber_id);
CREATE INDEX IF NOT EXISTS idx_bookings_start_time ON public.bookings (start_time);
CREATE INDEX IF NOT EXISTS idx_virtual_consults_client_id ON public.virtual_consults (client_id);
CREATE INDEX IF NOT EXISTS idx_chair_listings_org_id ON public.chair_listings (org_id);
CREATE INDEX IF NOT EXISTS idx_chair_rentals_listing_id ON public.chair_rentals (listing_id);
CREATE INDEX IF NOT EXISTS idx_chair_rentals_renter ON public.chair_rentals (renter_barber_id);
CREATE INDEX IF NOT EXISTS idx_flash_drops_barber_id ON public.flash_drops (barber_id);
CREATE INDEX IF NOT EXISTS idx_flash_drops_start ON public.flash_drops (start_time);

-- ---------------------------------------------------------------------------
-- Auth: create public.users row when a new auth user signs up
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.users (id, role, name, phone, avatar_url, digital_wallet_balance)
  VALUES (
    NEW.id,
    'client',
    COALESCE(NEW.raw_user_meta_data ->> 'name', ''),
    COALESCE(NEW.raw_user_meta_data ->> 'phone', NEW.phone),
    NEW.raw_user_meta_data ->> 'avatar_url',
    0
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Row Level Security (baseline — tighten per product rules later)
-- ---------------------------------------------------------------------------
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.barbers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.virtual_consults ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chair_listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chair_rentals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.flash_drops ENABLE ROW LEVEL SECURITY;

-- Authenticated users can read shared marketplace data
CREATE POLICY "users_select_authenticated"
  ON public.users FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "users_update_own"
  ON public.users FOR UPDATE TO authenticated
  USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

CREATE POLICY "organizations_select_authenticated"
  ON public.organizations FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "organizations_insert_owner"
  ON public.organizations FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "organizations_update_owner"
  ON public.organizations FOR UPDATE TO authenticated
  USING (auth.uid() = owner_id) WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "barbers_select_authenticated"
  ON public.barbers FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "barbers_insert_staff"
  ON public.barbers FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
    OR auth.uid() = user_id
  );

CREATE POLICY "barbers_update_staff"
  ON public.barbers FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
    OR auth.uid() = user_id
  );

CREATE POLICY "portfolio_select_authenticated"
  ON public.portfolio_posts FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "portfolio_insert_barber"
  ON public.portfolio_posts FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = barber_id AND b.user_id = auth.uid()
    )
  );

CREATE POLICY "portfolio_update_barber"
  ON public.portfolio_posts FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = barber_id AND b.user_id = auth.uid()
    )
  );

CREATE POLICY "services_select_authenticated"
  ON public.services FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "services_write_org_owner"
  ON public.services FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "services_update_org_owner"
  ON public.services FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "bookings_select_participants"
  ON public.bookings FOR SELECT TO authenticated
  USING (
    client_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = barber_id AND b.user_id = auth.uid()
    )
    OR EXISTS (
      SELECT 1 FROM public.barbers b
      JOIN public.organizations o ON o.id = b.org_id
      WHERE b.id = bookings.barber_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "bookings_insert_client"
  ON public.bookings FOR INSERT TO authenticated
  WITH CHECK (client_id = auth.uid());

CREATE POLICY "bookings_update_participants"
  ON public.bookings FOR UPDATE TO authenticated
  USING (
    client_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = barber_id AND b.user_id = auth.uid()
    )
    OR EXISTS (
      SELECT 1 FROM public.barbers b
      JOIN public.organizations o ON o.id = b.org_id
      WHERE b.id = bookings.barber_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "virtual_consults_select_own"
  ON public.virtual_consults FOR SELECT TO authenticated
  USING (client_id = auth.uid());

CREATE POLICY "virtual_consults_insert_own"
  ON public.virtual_consults FOR INSERT TO authenticated
  WITH CHECK (client_id = auth.uid());

CREATE POLICY "virtual_consults_update_own"
  ON public.virtual_consults FOR UPDATE TO authenticated
  USING (client_id = auth.uid());

CREATE POLICY "chair_listings_select_authenticated"
  ON public.chair_listings FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "chair_listings_write_org_owner"
  ON public.chair_listings FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "chair_listings_update_org_owner"
  ON public.chair_listings FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "chair_listings_delete_org_owner"
  ON public.chair_listings FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.organizations o
      WHERE o.id = org_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "chair_rentals_select_authenticated"
  ON public.chair_rentals FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "chair_rentals_insert_renter"
  ON public.chair_rentals FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = renter_barber_id AND b.user_id = auth.uid()
    )
  );

CREATE POLICY "flash_drops_select_authenticated"
  ON public.flash_drops FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "flash_drops_insert_own_barber"
  ON public.flash_drops FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = barber_id AND b.user_id = auth.uid()
    )
  );

CREATE POLICY "flash_drops_update_own_barber"
  ON public.flash_drops FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.barbers b
      WHERE b.id = barber_id AND b.user_id = auth.uid()
    )
  );
