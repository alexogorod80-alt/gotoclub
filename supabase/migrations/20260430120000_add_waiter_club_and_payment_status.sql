-- 1. Bind staff (waiters/admins) to a specific club.
ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS club_id uuid REFERENCES public.clubs(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS profiles_club_id_idx ON public.profiles(club_id);

-- 2. Order payment status (used by receipts and the card-payment emulation).
ALTER TABLE public.orders
    ADD COLUMN IF NOT EXISTS payment_status text NOT NULL DEFAULT 'unpaid'
    CHECK (payment_status IN ('unpaid', 'paid'));

CREATE INDEX IF NOT EXISTS orders_payment_status_idx ON public.orders(payment_status);
CREATE INDEX IF NOT EXISTS orders_booking_id_idx ON public.orders(booking_id);
