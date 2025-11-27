-- =====================================================
-- MÓDULO: Gestão de Encomendas (Packages)
-- Permite porteiros registrarem encomendas recebidas
-- e moradores visualizarem/retirarem suas encomendas
-- =====================================================

-- =====================================================
-- 1. ENUM PARA STATUS DAS ENCOMENDAS
-- =====================================================

CREATE TYPE package_status AS ENUM ('pending', 'delivered');

-- =====================================================
-- 2. TABELA DE ENCOMENDAS
-- =====================================================

CREATE TABLE packages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  condominium_id UUID REFERENCES condominiums(id) ON DELETE CASCADE NOT NULL,
  unit_id UUID REFERENCES units(id) ON DELETE CASCADE NOT NULL,
  recipient_name TEXT, -- Nome de quem recebeu (se não for o morador)
  photo_url TEXT NOT NULL, -- Caminho da foto no Storage
  status package_status DEFAULT 'pending' NOT NULL,
  received_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  delivered_at TIMESTAMP WITH TIME ZONE,
  delivered_to_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  
  -- Constraints
  CONSTRAINT valid_delivery CHECK (
    (status = 'pending' AND delivered_at IS NULL AND delivered_to_id IS NULL) OR
    (status = 'delivered' AND delivered_at IS NOT NULL AND delivered_to_id IS NOT NULL)
  )
);

-- =====================================================
-- 3. ÍNDICES PARA PERFORMANCE
-- =====================================================

CREATE INDEX idx_packages_condominium ON packages(condominium_id);
CREATE INDEX idx_packages_unit ON packages(unit_id);
CREATE INDEX idx_packages_status ON packages(status);
CREATE INDEX idx_packages_received_at ON packages(received_at DESC);

-- =====================================================
-- 4. TRIGGER PARA UPDATED_AT
-- =====================================================

CREATE TRIGGER update_packages_updated_at 
  BEFORE UPDATE ON packages 
  FOR EACH ROW 
  EXECUTE PROCEDURE update_updated_at_column();

-- =====================================================
-- 5. COMENTÁRIOS PARA DOCUMENTAÇÃO
-- =====================================================

COMMENT ON TABLE packages IS 'Registro de encomendas recebidas na portaria';
COMMENT ON COLUMN packages.recipient_name IS 'Nome de quem recebeu a encomenda na portaria (opcional)';
COMMENT ON COLUMN packages.photo_url IS 'URL da foto da encomenda armazenada no Supabase Storage';
COMMENT ON COLUMN packages.delivered_to_id IS 'ID do morador que retirou a encomenda';
