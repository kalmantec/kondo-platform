# 🚀 Supabase Setup - Kondo Web Admin

## 📋 Pré-requisitos

1. **Supabase CLI instalado**

   ```bash
   npm install -g supabase
   ```

2. **Projeto Supabase criado** (local ou cloud)

---

## 🔧 Passo 1: Gerar Tipos do Banco de Dados

### Opção A: Projeto Cloud (Produção)

```bash
# Obtenha seu PROJECT_ID no dashboard do Supabase (Settings > General)
supabase gen types typescript --project-id YOUR_PROJECT_ID > types/supabase.ts
```

### Opção B: Projeto Local (Desenvolvimento)

```bash
# Certifique-se de que o Supabase local está rodando
supabase start

# Gere os tipos do banco local
supabase gen types typescript --local > types/supabase.ts
```

### 📝 Resultado Esperado

O arquivo `types/supabase.ts` será gerado com toda a estrutura do banco:

```typescript
export interface Database {
  public: {
    Tables: {
      condominiums: {
        Row: { id: string; name: string; ... }
        Insert: { ... }
        Update: { ... }
      }
      units: {
        Row: { id: string; number: string; ... }
        Insert: { ... }
        Update: { ... }
      }
      // ... outras tabelas
    }
  }
}
```

---

## 🔑 Passo 2: Configurar Variáveis de Ambiente

1. **Copie o arquivo de exemplo:**

   ```bash
   cp .env.local.example .env.local
   ```

2. **Preencha as variáveis no `.env.local`:**

   ```env
   NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
   ```

3. **Onde encontrar essas informações:**
   - Dashboard Supabase → Settings → API
   - **URL**: Project URL
   - **ANON_KEY**: Project API keys → `anon` `public`

---

## 📦 Passo 3: Instalar Dependências

```bash
npm install @supabase/supabase-js @supabase/ssr
```

---

## ✅ Estrutura de Arquivos Criada

```
web/
├── types/
│   └── supabase.ts              # Tipos auto-gerados do banco
├── utils/
│   └── supabase/
│       ├── server.ts            # Cliente para Server Components
│       └── client.ts            # Cliente para Client Components
├── app/
│   └── examples/
│       ├── unit-query-example.tsx        # Exemplo Server Component
│       └── unit-query-client-example.tsx # Exemplo Client Component
├── .env.local.example           # Template de variáveis
└── README_SUPABASE_SETUP.md     # Este arquivo
```

---

## 🎯 Como Usar

### Server Component (Recomendado para SEO e Performance)

```typescript
import { createClient } from "@/utils/supabase/server";

export default async function MyPage() {
  const supabase = createClient();

  const { data, error } = await supabase
    .from("units")
    .select("*")
    .eq("id", "some-id")
    .single();

  return <div>{data?.number}</div>;
}
```

### Client Component (Para interatividade)

```typescript
"use client";

import { createClient } from "@/utils/supabase/client";
import { useEffect, useState } from "react";

export default function MyComponent() {
  const [data, setData] = useState(null);

  useEffect(() => {
    const supabase = createClient();

    supabase
      .from("units")
      .select("*")
      .then(({ data }) => setData(data));
  }, []);

  return <div>{/* render data */}</div>;
}
```

---

## 🔄 Atualizando os Tipos

Sempre que o schema do banco mudar, regenere os tipos:

```bash
# Local
supabase gen types typescript --local > types/supabase.ts

# Cloud
supabase gen types typescript --project-id YOUR_PROJECT_ID > types/supabase.ts
```

---

## 🛡️ Segurança

- ✅ **RLS habilitado**: Todas as tabelas têm Row Level Security
- ✅ **Multi-tenancy**: Usuários só veem dados do seu condomínio
- ✅ **Type-safe**: TypeScript previne erros em tempo de compilação
- ✅ **Environment variables**: Credenciais nunca commitadas no git

---

## 📚 Recursos Úteis

- [Supabase Docs - Next.js](https://supabase.com/docs/guides/getting-started/quickstarts/nextjs)
- [Supabase CLI Reference](https://supabase.com/docs/reference/cli/introduction)
- [TypeScript Support](https://supabase.com/docs/reference/javascript/typescript-support)

---

## ❓ Troubleshooting

### Erro: "Cannot find module '@/types/supabase'"

**Solução:** Certifique-se de que gerou os tipos:

```bash
supabase gen types typescript --local > types/supabase.ts
```

### Erro: "Invalid API key"

**Solução:** Verifique se as variáveis no `.env.local` estão corretas e reinicie o servidor:

```bash
npm run dev
```

### Erro: "Row Level Security policy violation"

**Solução:** Certifique-se de que:

1. RLS está habilitado nas tabelas
2. Policies foram criadas corretamente
3. Usuário está autenticado
