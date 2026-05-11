-- =====================================================
-- KUÍDACAR - SCRIPTS SQL PARA CRIAR TODAS AS TABELAS
-- Execute estes scripts no SQL Editor do painel do Supabase
-- =====================================================

-- =====================================================
-- 1. TABELA PRINCIPAL: service_requests
-- =====================================================
-- Tabela para armazenar solicitações de serviço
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

-- Índices para melhor performance
CREATE INDEX IF NOT EXISTS idx_service_requests_customer_id ON service_requests(customer_id);
CREATE INDEX IF NOT EXISTS idx_service_requests_provider_id ON service_requests(provider_id);
CREATE INDEX IF NOT EXISTS idx_service_requests_status ON service_requests(status);
CREATE INDEX IF NOT EXISTS idx_service_requests_created_at ON service_requests(created_at);

-- =====================================================
-- 1.1 TABELA FINALIZADO
-- =====================================================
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
CREATE POLICY "Allow all operations for finalizado" ON finalizado
FOR ALL USING (true);

-- =====================================================
-- 2. TABELA KV STORE: kv_store_9dc5328a
-- =====================================================
-- Tabela para armazenar dados temporários (tokens, usuários, etc.)
CREATE TABLE IF NOT EXISTS kv_store_9dc5328a (
  key TEXT NOT NULL PRIMARY KEY,
  value JSONB NOT NULL,
  is_online BOOLEAN DEFAULT false
);

ALTER TABLE kv_store_9dc5328a
  ADD COLUMN IF NOT EXISTS is_online BOOLEAN DEFAULT false;

-- Índice para melhor performance
CREATE INDEX IF NOT EXISTS idx_kv_store_key ON kv_store_9dc5328a(key);

-- =====================================================
-- 3. TABELA DE PERFIS DE USUÁRIO (OPCIONAL)
-- =====================================================
-- Tabela para armazenar informações adicionais dos usuários
-- (providerType, vehicleModel, vehiclePlate, etc.)
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT NOT NULL,
  avatar TEXT,
  name TEXT,
  phone TEXT,
  role TEXT DEFAULT 'customer', -- 'customer' ou 'provider'
  provider_type TEXT, -- Tipo de serviço prestado (ex: 'Troca de Pneu', 'Bateria')
  vehicle_model TEXT, -- Modelo do veículo do prestador
  vehicle_plate TEXT, -- Placa do veículo do prestador
  is_online BOOLEAN DEFAULT false, -- Status online do prestador
  location JSONB, -- Localização atual do prestador
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índices para a tabela profiles
CREATE INDEX IF NOT EXISTS idx_profiles_role ON profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_provider_type ON profiles(provider_type);
CREATE INDEX IF NOT EXISTS idx_profiles_is_online ON profiles(is_online);

-- =====================================================
-- 4. TABELA DE HISTÓRICO DE SERVIÇOS (OPCIONAL)
-- =====================================================
-- Tabela para armazenar histórico completo de serviços realizados
CREATE TABLE IF NOT EXISTS service_history (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  service_request_id TEXT REFERENCES service_requests(id) ON DELETE CASCADE,
  customer_id TEXT,
  provider_id TEXT,
  mechanic_name TEXT,
  service_type TEXT NOT NULL,
  description TEXT,
  location JSONB,
  final_price INTEGER,
  status TEXT DEFAULT 'completed',
  rating INTEGER CHECK (rating >= 1 AND rating <= 5), -- Avaliação de 1 a 5
  customer_feedback TEXT,
  provider_feedback TEXT,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índices para a tabela service_history
CREATE INDEX IF NOT EXISTS idx_service_history_customer_id ON service_history(customer_id);
CREATE INDEX IF NOT EXISTS idx_service_history_provider_id ON service_history(provider_id);
CREATE INDEX IF NOT EXISTS idx_service_history_status ON service_history(status);
CREATE INDEX IF NOT EXISTS idx_service_history_created_at ON service_history(created_at);

-- =====================================================
-- 5. HABILITAR ROW LEVEL SECURITY (RLS)
-- =====================================================

-- RLS para service_requests
ALTER TABLE service_requests ENABLE ROW LEVEL SECURITY;

-- Política permissiva para desenvolvimento (todos podem ler/escrever)
-- ATENÇÃO: Em produção, crie políticas mais restritivas!
CREATE POLICY "Allow all operations for service_requests" ON service_requests
FOR ALL USING (true);

-- RLS para kv_store_9dc5328a
ALTER TABLE kv_store_9dc5328a ENABLE ROW LEVEL SECURITY;

-- Política permissiva para desenvolvimento
CREATE POLICY "Allow all operations for kv_store" ON kv_store_9dc5328a
FOR ALL USING (true);

-- RLS para profiles
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Política para usuários verem apenas seu próprio perfil
CREATE POLICY "Users can view own profile" ON profiles
FOR SELECT USING (auth.uid() = id);

-- Política para usuários atualizarem seu próprio perfil
CREATE POLICY "Users can update own profile" ON profiles
FOR UPDATE USING (auth.uid() = id);

-- Política para usuários inserirem seu próprio perfil
CREATE POLICY "Users can insert own profile" ON profiles
FOR INSERT WITH CHECK (auth.uid() = id);

-- Política para administradores verem todos os perfis
CREATE POLICY "Admins can view all profiles" ON profiles
FOR ALL USING (
  EXISTS (
    SELECT 1 FROM auth.users
    WHERE auth.users.id = auth.uid()
    AND auth.users.raw_user_meta_data->>'role' = 'admin'
  )
);

-- RLS para service_history
ALTER TABLE service_history ENABLE ROW LEVEL SECURITY;

-- Política para usuários verem histórico de seus próprios serviços
CREATE POLICY "Users can view own service history" ON service_history
FOR SELECT USING (
  auth.uid()::text = customer_id OR
  auth.uid()::text = provider_id
);

-- Política para inserir histórico (apenas providers)
CREATE POLICY "Providers can insert service history" ON service_history
FOR INSERT WITH CHECK (auth.uid()::text = provider_id);

-- =====================================================-- 5. TABELA DE NOTIFICAÇÕES
-- =====================================================
CREATE TABLE IF NOT EXISTS notifications (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  request_id TEXT,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  payload JSONB,
  status TEXT DEFAULT 'unread',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_request_id ON notifications(request_id);
CREATE INDEX IF NOT EXISTS idx_notifications_status ON notifications(status);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at);

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow all operations for notifications" ON notifications
FOR ALL USING (true);

-- =====================================================-- 6. FUNCTIONS ÚTEIS (OPCIONAIS)
-- =====================================================

-- Function para atualizar updated_at automaticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers para updated_at
CREATE TRIGGER update_service_requests_updated_at
    BEFORE UPDATE ON service_requests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- 7. DADOS DE TESTE (OPCIONAIS)
-- =====================================================

-- Inserir alguns dados de teste na tabela service_requests
-- (Descomente as linhas abaixo se quiser dados de exemplo)

/*
INSERT INTO service_requests (id, customer_id, provider_id, mechanic_name, type, description, location, estimated_price, status) VALUES
('test-1', 'user-123', 'provider-456', 'João Mecânico', 'Troca de Pneu', 'Preciso trocar pneu furado', '{"lat": -8.8383, "lng": 13.2344, "address": "Av. 4 de Fevereiro, Luanda"}', 6000, 'pending'),
('test-2', 'user-789', 'provider-101', 'Maria Assistência', 'Bateria', 'Bateria descarregada', '{"lat": -8.8390, "lng": 13.2350, "address": "Rua da Missão, Luanda"}', 8000, 'in_progress'),
('test-3', 'user-456', 'provider-202', 'Carlos Guincho', 'Guincho', 'Veículo quebrado na estrada', '{"lat": -8.8400, "lng": 13.2360, "address": "Via Expressa, Luanda"}', 12000, 'completed');
*/

-- =====================================================
-- FIM DOS SCRIPTS SQL
-- =====================================================

-- INSTRUÇÕES:
-- 1. Execute todo este script no SQL Editor do Supabase
-- 2. Verifique se todas as tabelas foram criadas com sucesso
-- 3. Teste a conexão executando: npm run test-db