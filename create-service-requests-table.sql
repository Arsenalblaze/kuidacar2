-- SQL para criar a tabela service_requests no Supabase
-- Execute este script no SQL Editor do painel do Supabase

CREATE TABLE IF NOT EXISTS service_requests (
  id TEXT PRIMARY KEY,
  customer_id TEXT,
  provider_id TEXT,
  mechanic_name TEXT,
  type TEXT NOT NULL,
  description TEXT,
  location JSONB,
  estimated_price INTEGER,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Criar índices para melhor performance
CREATE INDEX IF NOT EXISTS idx_service_requests_customer_id ON service_requests(customer_id);
CREATE INDEX IF NOT EXISTS idx_service_requests_provider_id ON service_requests(provider_id);
CREATE INDEX IF NOT EXISTS idx_service_requests_status ON service_requests(status);
CREATE INDEX IF NOT EXISTS idx_service_requests_created_at ON service_requests(created_at);

-- Habilitar RLS (Row Level Security)
ALTER TABLE service_requests ENABLE ROW LEVEL SECURITY;

-- Política para permitir leitura/escrita pública (para desenvolvimento)
-- Em produção, crie políticas mais restritivas
CREATE POLICY "Allow all operations for service_requests" ON service_requests
FOR ALL USING (true);