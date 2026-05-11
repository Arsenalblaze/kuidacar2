
  # Aplicativo de Assistência Rodoviária

  This is a code bundle for Aplicativo de Assistência Rodoviária. The original project is available at https://www.figma.com/design/1aOvQX2cth6p82dyUnh2ED/Aplicativo-de-Assist%C3%AAncia-Rodovi%C3%A1ria.

  ## Backend

  Este projeto usa **Supabase** como backend principal com Edge Functions implementadas em TypeScript/Hono.

  - **URL da API**: `https://befxsozetzwgouurhduy.supabase.co/functions/v1/make-server-9dc5328a`
  - **Funcionalidades**: Autenticação, solicitações de serviço, rastreamento em tempo real
  - **Setup**: Ver [SUPABASE_README.md](./SUPABASE_README.md) para instruções completas

**Nota**: Este projeto não usa mock-server local. Todas as operações são realizadas com o backend Supabase real.

## 🚨 Problema de Conectividade - SOLUÇÃO: Banco Real

### ✅ Solução Implementada: Acesso Direto ao Supabase

O app agora conecta **diretamente ao banco de dados Supabase** (sem Edge Functions), salvando dados reais na tabela `service_requests`.

### 🗄️ Configuração do Banco de Dados

#### **Scripts SQL Disponíveis:**

**1. Tabelas Essenciais (Recomendado):**
- Execute `create-essential-tables.sql` para criar apenas as tabelas necessárias
- Inclui: `service_requests` e `kv_store_9dc5328a`

**2. Tabelas Completas (Opcional):**
- Execute `create-all-tables.sql` para criar todas as tabelas possíveis
- Inclui: `service_requests`, `kv_store_9dc5328a`, `profiles`, `service_history`

#### **Como Executar:**
1. Acesse o **painel do Supabase** → **SQL Editor**
2. Copie e cole o conteúdo do arquivo SQL desejado
3. Clique em **Run** para executar

#### **Exemplo - Tabela service_requests:**
```sql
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
```

**2. Verificar Conexão:**

O app agora salva dados diretamente no Supabase. Não é mais necessário mock server!

### 📊 Funcionalidades Disponíveis

- ✅ **Criar solicitações** - Salvas na tabela `service_requests`
- ✅ **Buscar solicitações** - Consulta direta do banco
- ✅ **Seleção de mecânico** - Campo `mechanic_name` adicionado
- ✅ **Dados persistentes** - Tudo salvo no Supabase real

### 🔧 Arquivos Modificados

- `src/app/utils/supabase-direct.ts` - Nova API direta para Supabase
- `src/app/utils/api.ts` - Atualizado para usar API direta
- `create-service-requests-table.sql` - Script SQL para criar tabela
  