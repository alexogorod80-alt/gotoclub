-- 1. Добавляем избранное в профили
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS favorite_clubs text[] DEFAULT '{}',
ADD COLUMN IF NOT EXISTS favorite_menu_items text[] DEFAULT '{}';

-- 2. Добавляем user_id в бронирования для истории
ALTER TABLE public.bookings 
ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id);

-- 3. Связываем заказы с юзером и конкретной бронью
ALTER TABLE public.orders 
ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id),
ADD COLUMN IF NOT EXISTS booking_id uuid REFERENCES public.bookings(id);

-- 4. Исправляем связь в вызовах официанта
ALTER TABLE public.waiter_calls 
DROP CONSTRAINT IF EXISTS waiter_calls_club_id_fkey,
ADD CONSTRAINT waiter_calls_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.clubs(id);
