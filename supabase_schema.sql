-- =============================================
-- CAFE APP - SUPABASE DATABASE SCHEMA
-- =============================================

-- 1. PROFILES TABLE (extends Supabase auth.users)
-- =============================================
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    name TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin', 'cashier')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Policies for profiles
CREATE POLICY "Users can view their own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Admin can view all profiles" ON profiles
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
    );

CREATE POLICY "Users can update their own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Enable insert for authenticated users" ON profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Function to handle new user signup
-- Using SECURITY DEFINER and SET search_path to bypass RLS
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, email, name, role)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'name', 'User'),
        COALESCE(NEW.raw_user_meta_data->>'role', 'user')
    );
    RETURN NEW;
END;
$$;

-- Drop existing trigger if exists
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Trigger for new user signup
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- 2. CATEGORIES TABLE
-- =============================================
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Everyone can view categories
CREATE POLICY "Anyone can view categories" ON categories
    FOR SELECT TO authenticated USING (true);

-- Only admin can manage categories
CREATE POLICY "Admin can manage categories" ON categories
    FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
    );

-- 3. MENU_ITEMS TABLE
-- =============================================
CREATE TABLE menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    image_url TEXT,
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;

-- Everyone can view menu items
CREATE POLICY "Anyone can view menu items" ON menu_items
    FOR SELECT TO authenticated USING (true);

-- Only admin can manage menu items
CREATE POLICY "Admin can manage menu items" ON menu_items
    FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
    );

-- 4. ORDERS TABLE
-- =============================================
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    table_number INTEGER NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_method TEXT NOT NULL CHECK (payment_method IN ('cash', 'qris')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'done', 'cancelled')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Users can view their own orders
CREATE POLICY "Users can view their own orders" ON orders
    FOR SELECT USING (auth.uid() = user_id);

-- Admin and Cashier can view all orders
CREATE POLICY "Staff can view all orders" ON orders
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'cashier'))
    );

-- Users can create their own orders
CREATE POLICY "Users can create orders" ON orders
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Cashier and Admin can update orders
CREATE POLICY "Staff can update orders" ON orders
    FOR UPDATE USING (
        EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'cashier'))
    );

-- 5. ORDER_ITEMS TABLE
-- =============================================
CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Users can view their own order items
CREATE POLICY "Users can view their own order items" ON order_items
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid())
    );

-- Staff can view all order items
CREATE POLICY "Staff can view all order items" ON order_items
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'cashier'))
    );

-- Users can create order items for their orders
CREATE POLICY "Users can create order items" ON order_items
    FOR INSERT WITH CHECK (
        EXISTS (SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid())
    );

-- 6. FUNCTION TO UPDATE updated_at
-- =============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_orders_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 7. SAMPLE DATA (Optional - Run after creating tables)
-- =============================================

-- Insert sample categories
INSERT INTO categories (name, description) VALUES
    ('Coffee', 'Hot and cold coffee drinks'),
    ('Tea', 'Various tea selections'),
    ('Pastries', 'Fresh baked goods'),
    ('Snacks', 'Light bites and snacks'),
    ('Beverages', 'Non-coffee drinks');

-- Insert sample menu items
INSERT INTO menu_items (name, description, price, category_id, is_available) VALUES
    ('Espresso', 'Strong Italian coffee', 25000, (SELECT id FROM categories WHERE name = 'Coffee'), true),
    ('Americano', 'Espresso with hot water', 28000, (SELECT id FROM categories WHERE name = 'Coffee'), true),
    ('Cappuccino', 'Espresso with steamed milk foam', 32000, (SELECT id FROM categories WHERE name = 'Coffee'), true),
    ('Cafe Latte', 'Espresso with steamed milk', 35000, (SELECT id FROM categories WHERE name = 'Coffee'), true),
    ('Iced Coffee', 'Cold brewed coffee with ice', 30000, (SELECT id FROM categories WHERE name = 'Coffee'), true),
    ('Green Tea', 'Japanese green tea', 22000, (SELECT id FROM categories WHERE name = 'Tea'), true),
    ('Earl Grey', 'Classic black tea with bergamot', 22000, (SELECT id FROM categories WHERE name = 'Tea'), true),
    ('Matcha Latte', 'Japanese matcha with milk', 35000, (SELECT id FROM categories WHERE name = 'Tea'), true),
    ('Croissant', 'Buttery French pastry', 25000, (SELECT id FROM categories WHERE name = 'Pastries'), true),
    ('Chocolate Muffin', 'Rich chocolate muffin', 28000, (SELECT id FROM categories WHERE name = 'Pastries'), true),
    ('Cheesecake', 'Creamy New York cheesecake', 45000, (SELECT id FROM categories WHERE name = 'Pastries'), true),
    ('French Fries', 'Crispy golden fries', 25000, (SELECT id FROM categories WHERE name = 'Snacks'), true),
    ('Sandwich', 'Grilled chicken sandwich', 38000, (SELECT id FROM categories WHERE name = 'Snacks'), true),
    ('Orange Juice', 'Fresh squeezed orange juice', 28000, (SELECT id FROM categories WHERE name = 'Beverages'), true),
    ('Mineral Water', 'Bottled mineral water', 10000, (SELECT id FROM categories WHERE name = 'Beverages'), true);

-- =============================================
-- NOTES FOR SETUP:
-- =============================================
-- 1. Create a new Supabase project at https://supabase.com
-- 2. Run this SQL in the SQL Editor
-- 3. Get your project URL and anon key from Settings > API
-- 4. Update the Flutter app with your credentials
-- 
-- To create admin/cashier accounts:
-- Register normally, then update the role in the profiles table:
-- UPDATE profiles SET role = 'admin' WHERE email = 'admin@example.com';
-- UPDATE profiles SET role = 'cashier' WHERE email = 'cashier@example.com';

-- =============================================
-- STORAGE BUCKET SETUP (Run in SQL Editor)
-- =============================================
-- Create the menu-images storage bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('menu-images', 'menu-images', true)
ON CONFLICT (id) DO NOTHING;

-- Allow public read access to menu images
CREATE POLICY "Public can view menu images"
ON storage.objects FOR SELECT
USING (bucket_id = 'menu-images');

-- Allow authenticated users to upload menu images
CREATE POLICY "Authenticated users can upload menu images"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'menu-images' 
    AND auth.role() = 'authenticated'
);

-- Allow authenticated users to update their uploads
CREATE POLICY "Authenticated users can update menu images"
ON storage.objects FOR UPDATE
USING (bucket_id = 'menu-images' AND auth.role() = 'authenticated');

-- Allow authenticated users to delete menu images
CREATE POLICY "Authenticated users can delete menu images"
ON storage.objects FOR DELETE
USING (bucket_id = 'menu-images' AND auth.role() = 'authenticated');
