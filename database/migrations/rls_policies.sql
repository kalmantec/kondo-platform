-- =====================================================
-- CondoPlatform - Row Level Security (RLS) Policies
-- Multi-tenancy estrito: usuários só veem dados do seu condomínio
-- =====================================================

-- =====================================================
-- 1. HABILITAR RLS EM TODAS AS TABELAS
-- =====================================================

ALTER TABLE public.condominiums ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.units ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.unit_residents ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 2. FUNÇÃO AUXILIAR: get_user_condo_ids()
-- Retorna os IDs dos condomínios que o usuário tem acesso
-- =====================================================

CREATE OR REPLACE FUNCTION public.get_user_condo_ids()
RETURNS TABLE (condominium_id UUID)
LANGUAGE SQL
SECURITY DEFINER
STABLE
AS $$
  SELECT DISTINCT c.id
  FROM public.condominiums c
  INNER JOIN public.blocks b ON b.condominium_id = c.id
  INNER JOIN public.units u ON u.block_id = b.id
  INNER JOIN public.unit_residents ur ON ur.unit_id = u.id
  WHERE ur.profile_id = auth.uid();
$$;

-- =====================================================
-- 3. POLICIES DE LEITURA (SELECT)
-- =====================================================

-- -----------------------------------------------------
-- PROFILES: Usuário pode ler seu próprio perfil
-- -----------------------------------------------------

CREATE POLICY "Users can read their own profile"
ON public.profiles
FOR SELECT
TO authenticated
USING (auth.uid() = id);

-- -----------------------------------------------------
-- CONDOMINIUMS: Usuário pode ler condomínios aos quais pertence
-- -----------------------------------------------------

CREATE POLICY "Users can read their condominiums"
ON public.condominiums
FOR SELECT
TO authenticated
USING (
  id IN (SELECT condominium_id FROM public.get_user_condo_ids())
);

-- -----------------------------------------------------
-- BLOCKS: Usuário pode ler blocos do seu condomínio
-- -----------------------------------------------------

CREATE POLICY "Users can read blocks from their condominiums"
ON public.blocks
FOR SELECT
TO authenticated
USING (
  condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
);

-- -----------------------------------------------------
-- UNITS: Usuário pode ler unidades do seu condomínio
-- -----------------------------------------------------

CREATE POLICY "Users can read units from their condominiums"
ON public.units
FOR SELECT
TO authenticated
USING (
  block_id IN (
    SELECT b.id
    FROM public.blocks b
    WHERE b.condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  )
);

-- -----------------------------------------------------
-- UNIT_RESIDENTS: Usuário pode ler moradores do seu condomínio
-- -----------------------------------------------------

CREATE POLICY "Users can read residents from their condominiums"
ON public.unit_residents
FOR SELECT
TO authenticated
USING (
  unit_id IN (
    SELECT u.id
    FROM public.units u
    INNER JOIN public.blocks b ON u.block_id = b.id
    WHERE b.condominium_id IN (SELECT condominium_id FROM public.get_user_condo_ids())
  )
);

-- =====================================================
-- COMENTÁRIOS E DOCUMENTAÇÃO
-- =====================================================

COMMENT ON FUNCTION public.get_user_condo_ids() IS 
'Retorna os IDs dos condomínios aos quais o usuário autenticado tem acesso através da relação unit_residents -> units -> blocks -> condominiums';

COMMENT ON POLICY "Users can read their own profile" ON public.profiles IS 
'Permite que usuários leiam apenas seu próprio perfil';

COMMENT ON POLICY "Users can read their condominiums" ON public.condominiums IS 
'Multi-tenancy: usuários só podem ler condomínios aos quais pertencem';

COMMENT ON POLICY "Users can read blocks from their condominiums" ON public.blocks IS 
'Multi-tenancy: usuários só podem ler blocos de seus condomínios';

COMMENT ON POLICY "Users can read units from their condominiums" ON public.units IS 
'Multi-tenancy: usuários só podem ler unidades de seus condomínios';

COMMENT ON POLICY "Users can read residents from their condominiums" ON public.unit_residents IS 
'Multi-tenancy: usuários só podem ler moradores de seus condomínios';
