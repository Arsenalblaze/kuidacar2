-- =====================================================
-- KUÍDACAR - TABELAS ESSENCIAIS (VERSÃO SIMPLIFICADA)
-- Execute apenas este script se quiser apenas o básico
-- =====================================================

-- 1. TABELA PRINCIPAL: service_requests
CREATE TABLE IF NOT EXISTS service_requests (
  id TEXT PRIMARY KEY,
  customer_id TEXT,
  provider_id TEXT,
  mechanic_name TEXT,
  type TEXT NOT NULL,
  description TEXT,
  location JSONB,
  provider_location JSONB,
  estimated_price INTEGER,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índices essenciais
CREATE INDEX IF NOT EXISTS idx_service_requests_customer_id ON service_requests(customer_id);
CREATE INDEX IF NOT EXISTS idx_service_requests_provider_id ON service_requests(provider_id);
CREATE INDEX IF NOT EXISTS idx_service_requests_status ON service_requests(status);

-- 1.1 TABELA FINALIZADO
CREATE TABLE IF NOT EXISTS finalizado (
  id TEXT PRIMARY KEY,
  customer_id TEXT,
  provider_id TEXT,
  mechanic_name TEXT,
  type TEXT NOT NULL,
  description TEXT,
  location JSONB,
  provider_location JSONB,
  estimated_price INTEGER,
  final_price INTEGER,
  status TEXT DEFAULT 'completed',
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ,
  finalized_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_finalizado_customer_id ON finalizado(customer_id);
CREATE INDEX IF NOT EXISTS idx_finalizado_provider_id ON finalizado(provider_id);
CREATE INDEX IF NOT EXISTS idx_finalizado_status ON finalizado(status);
CREATE INDEX IF NOT EXISTS idx_finalizado_created_at ON finalizado(created_at);
CREATE INDEX IF NOT EXISTS idx_finalizado_finalized_at ON finalizado(finalized_at);

ALTER TABLE finalizado ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow all operations for finalizado" ON finalizado FOR ALL USING (true);

-- 2. TABELA KV STORE: kv_store_9dc5328a
CREATE TABLE IF NOT EXISTS kv_store_9dc5328a (
  key TEXT NOT NULL PRIMARY KEY,
  value JSONB NOT NULL,
  is_online BOOLEAN DEFAULT false,
  provider_location JSONB
);

ALTER TABLE kv_store_9dc5328a
  ADD COLUMN IF NOT EXISTS is_online BOOLEAN DEFAULT false;

ALTER TABLE kv_store_9dc5328a
  ADD COLUMN IF NOT EXISTS provider_location JSONB;

-- 3. TABELA DE PERFIS: profiles
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT NOT NULL,
  avatar TEXT,
  name TEXT,
  phone TEXT,
  role TEXT DEFAULT 'customer', -- 'customer' ou 'provider'
  provider_type TEXT,
  vehicle_model TEXT,
  vehicle_plate TEXT,
  is_online BOOLEAN DEFAULT false,
  location JSONB,
  rating DECIMAL(3,2) DEFAULT 5.0,
  total_reviews INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. TABELA DE MENSAGENS/CHAT: messages
CREATE TABLE IF NOT EXISTS messages (
  id TEXT PRIMARY KEY,
  request_id TEXT NOT NULL,
  sender_id UUID NOT NULL,
  receiver_id UUID NOT NULL,
  content TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. TABELA DE AVALIAÇÕES: ratings
CREATE TABLE IF NOT EXISTS ratings (
  id TEXT PRIMARY KEY,
  request_id TEXT NOT NULL,
  rater_id UUID NOT NULL,
  rated_user_id UUID NOT NULL,
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_profiles_is_online ON profiles(is_online);
CREATE INDEX IF NOT EXISTS idx_messages_request_id ON messages(request_id);
CREATE INDEX IF NOT EXISTS idx_messages_sender_id ON messages(sender_id);
CREATE INDEX IF NOT EXISTS idx_messages_receiver_id ON messages(receiver_id);
CREATE INDEX IF NOT EXISTS idx_ratings_request_id ON ratings(request_id);
CREATE INDEX IF NOT EXISTS idx_ratings_rated_user_id ON ratings(rated_user_id);

-- Índices essenciais
CREATE INDEX IF NOT EXISTS idx_kv_store_key ON kv_store_9dc5328a(key);

-- 3. HABILITAR RLS (Row Level Security)
ALTER TABLE service_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE kv_store_9dc5328a ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE ratings ENABLE ROW LEVEL SECURITY;

-- Políticas permissivas para desenvolvimento
CREATE POLICY "Allow all operations for service_requests" ON service_requests FOR ALL USING (true);
CREATE POLICY "Allow all operations for kv_store" ON kv_store_9dc5328a FOR ALL USING (true);
CREATE POLICY "Allow all operations for profiles" ON profiles FOR ALL USING (true);
CREATE POLICY "Allow all operations for messages" ON messages FOR ALL USING (true);
CREATE POLICY "Allow all operations for ratings" ON ratings FOR ALL USING (true);

-- =====================================================
-- FIM - SCRIPTS ESSENCIAIS
-- =====================================================