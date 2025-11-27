-- =====================================================
-- RLS POLICIES: Gestão de Encomendas (Packages)
-- Multi-tenancy + Controle de Acesso por Role
-- =====================================================

-- =====================================================
-- 1. HABILITAR RLS
-- =====================================================

ALTER TABLE packages ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 2. FUNÇÃO AUXILIAR: Verificar Role do Usuário
-- =====================================================

CREATE OR REPLACE FUNCTION public.get_user_role()
RETURNS app_role
LANGUAGE SQL
SECURITY DEFINER
STABLE
AS $$
  SELECT role
  FROM public.profiles
  WHERE id = auth.uid();
$$;

-- =====================================================
-- 3. POLICIES DE LEITURA (SELECT)
-- =====================================================

-- Policy 1: Admin e Porteiros podem ver TODAS as encomendas do condomínio
CREATE POLICY "Admins and porters can view all packages"
ON packages
FOR SELECT
TO authenticated
USING (
  condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  AND get_user_role() IN ('admin', 'porter')
);

-- Policy 2: Moradores podem ver apenas encomendas das suas unidades
CREATE POLICY "Residents can view their own unit packages"
ON packages
FOR SELECT
TO authenticated
USING (
  unit_id IN (
    SELECT ur.unit_id
    FROM unit_residents ur
    WHERE ur.profile_id = auth.uid()
  )
);

-- =====================================================
-- 4. POLICIES DE CRIAÇÃO (INSERT)
-- =====================================================

-- Policy 3: Apenas Porteiros e Admins podem registrar encomendas
CREATE POLICY "Porters and admins can create packages"
ON packages
FOR INSERT
TO authenticated
WITH CHECK (
  condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  AND get_user_role() IN ('admin', 'porter')
);

-- =====================================================
-- 5. POLICIES DE ATUALIZAÇÃO (UPDATE)
-- =====================================================

-- Policy 4: Porteiros/Admins podem atualizar qualquer encomenda
CREATE POLICY "Porters and admins can update packages"
ON packages
FOR UPDATE
TO authenticated
USING (
  condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  AND get_user_role() IN ('admin', 'porter')
)
WITH CHECK (
  condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  AND get_user_role() IN ('admin', 'porter')
);

-- Policy 5: Moradores podem marcar como entregue (apenas suas encomendas)
CREATE POLICY "Residents can mark their packages as delivered"
ON packages
FOR UPDATE
TO authenticated
USING (
  unit_id IN (
    SELECT ur.unit_id
    FROM unit_residents ur
    WHERE ur.profile_id = auth.uid()
  )
  AND status = 'pending'
)
WITH CHECK (
  status = 'delivered'
  AND delivered_to_id = auth.uid()
  AND delivered_at IS NOT NULL
);

-- =====================================================
-- 6. POLICIES DE EXCLUSÃO (DELETE)
-- =====================================================

-- Policy 6: Apenas Admins podem deletar encomendas
CREATE POLICY "Only admins can delete packages"
ON packages
FOR DELETE
TO authenticated
USING (
  condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  AND get_user_role() = 'admin'
);

-- =====================================================
-- 7. COMENTÁRIOS PARA DOCUMENTAÇÃO
-- =====================================================

COMMENT ON POLICY "Admins and porters can view all packages" ON packages IS 
'Permite que admins e porteiros vejam todas as encomendas do condomínio';

COMMENT ON POLICY "Residents can view their own unit packages" ON packages IS 
'Moradores só podem ver encomendas das unidades onde residem';

COMMENT ON POLICY "Porters and admins can create packages" ON packages IS 
'Apenas porteiros e admins podem registrar novas encomendas';

COMMENT ON POLICY "Residents can mark their packages as delivered" ON packages IS 
'Moradores podem marcar suas próprias encomendas como retiradas';
