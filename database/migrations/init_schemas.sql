-- 1. Configurações Iniciais
create extension if not exists "uuid-ossp";

-- Enum para Tipos de Usuário (Facilita validação no Front)
create type app_role as enum ('admin', 'syndic', 'porter', 'resident');

-- 2. Tabela de Condomínios (O Cliente SaaS)
create table condominiums (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  address text,
  cnpj text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- 3. Tabela de Perfis Públicos (Espelho do auth.users)
-- O Supabase gerencia auth em uma schema separado. Precisamos dessa tabela
-- para guardar dados "bussiness" do usuário.
create table profiles (
  id uuid references auth.users on delete cascade not null primary key,
  full_name text,
  cpf text unique,
  avatar_url text,
  role app_role default 'resident',
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- 4. Blocos/Torres
create table blocks (
  id uuid primary key default uuid_generate_v4(),
  condominium_id uuid references condominiums(id) on delete cascade not null,
  name text not null, -- Ex: "Bloco A", "Torre Sul"
  created_at timestamp with time zone default now()
);

-- 5. Unidades (Apartamentos)
create table units (
  id uuid primary key default uuid_generate_v4(),
  block_id uuid references blocks(id) on delete cascade not null,
  number text not null, -- Ex: "101", "1202B"
  floor int, -- Andar
  created_at timestamp with time zone default now()
);

-- 6. Tabela Pivô: Moradores <-> Unidades
-- Um morador pode ter mais de um apto (investidor) ou morar em aptos diferentes.
create table unit_residents (
  id uuid primary key default uuid_generate_v4(),
  unit_id uuid references units(id) on delete cascade not null,
  profile_id uuid references profiles(id) on delete cascade not null,
  is_owner boolean default false, -- Se é proprietário ou inquilino
  created_at timestamp with time zone default now(),
  unique(unit_id, profile_id) -- Evita duplicidade
);

-- 7. Trigger Automático para criar Profile ao cadastrar Auth
-- Isso economiza código no Backend. Criou usuário no Auth -> Cria Profile.
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, role)
  values (new.id, new.raw_user_meta_data->>'full_name', 'resident');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 8. Trigger para updated_at (Manutenção básica)
create or replace function update_updated_at_column()
returns trigger as $$
begin
   new.updated_at = now();
   return new;
end;
$$ language 'plpgsql';

create trigger update_profiles_updated_at before update on profiles for each row execute procedure update_updated_at_column();
create trigger update_condos_updated_at before update on condominiums for each row execute procedure update_updated_at_column();