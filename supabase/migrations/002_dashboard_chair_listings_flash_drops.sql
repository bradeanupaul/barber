-- Upgrade path from legacy single-table chair_rentals (org + barber + dates + hourly only).
-- Safe to run once on existing projects; fresh installs can use schema.sql only.

DROP POLICY IF EXISTS "chair_rentals_select_authenticated" ON public.chair_rentals;
DROP POLICY IF EXISTS "chair_rentals_write_org_owner" ON public.chair_rentals;
DROP POLICY IF EXISTS "chair_rentals_update_org_owner" ON public.chair_rentals;

DROP TABLE IF EXISTS public.chair_rentals CASCADE;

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

CREATE INDEX IF NOT EXISTS idx_chair_listings_org_id ON public.chair_listings (org_id);
CREATE INDEX IF NOT EXISTS idx_chair_rentals_listing_id ON public.chair_rentals (listing_id);
CREATE INDEX IF NOT EXISTS idx_chair_rentals_renter ON public.chair_rentals (renter_barber_id);
CREATE INDEX IF NOT EXISTS idx_flash_drops_barber_id ON public.flash_drops (barber_id);
CREATE INDEX IF NOT EXISTS idx_flash_drops_start ON public.flash_drops (start_time);

ALTER TABLE public.chair_listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chair_rentals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.flash_drops ENABLE ROW LEVEL SECURITY;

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
