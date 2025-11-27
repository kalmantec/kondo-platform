# 🔐 Login Page - Kondo Web Admin

## 📋 Visão Geral

Página de login moderna e responsiva para o Kondo Web Admin, construída com Next.js 14+ App Router, Tailwind CSS e Supabase Auth.

---

## ✨ Features Implementadas

### 🎨 Design & UX

- ✅ **Visual Clean e Profissional**: Estilo Shadcn/UI com gradientes sutis
- ✅ **Mobile-First**: Totalmente responsivo para todos os dispositivos
- ✅ **Animações Suaves**: Transições e feedback visual agradável
- ✅ **Estados Visuais**: Loading, erro, sucesso claramente indicados
- ✅ **Acessibilidade**: Labels, autocomplete e foco bem definidos

### 🔧 Funcionalidades Técnicas

- ✅ **Autenticação Supabase**: Login com e-mail e senha
- ✅ **Validação de Formulário**: HTML5 validation + feedback visual
- ✅ **Loading State**: Spinner animado durante requisição
- ✅ **Error Handling**: Alertas visuais para erros de autenticação
- ✅ **Redirecionamento Automático**: Para `/dashboard` após login bem-sucedido
- ✅ **Proteção de Rotas**: Middleware para autenticação global

---

## 📁 Arquivos Criados

```
web/
├── app/
│   ├── login/
│   │   └── page.tsx                 # Página de login (Client Component)
│   └── dashboard/
│       └── page.tsx                 # Dashboard protegido (Server Component)
├── middleware.ts                    # Proteção de rotas e refresh de sessão
├── tailwind.config.ts               # Configuração com animações customizadas
├── package.json                     # Dependências do projeto
└── README_LOGIN.md                  # Este arquivo
```

---

## 🚀 Como Usar

### 1. Instalar Dependências

```bash
cd web
npm install
```

### 2. Configurar Variáveis de Ambiente

Certifique-se de que o arquivo `.env.local` existe com as credenciais do Supabase:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

### 3. Rodar o Servidor de Desenvolvimento

```bash
npm run dev
```

### 4. Acessar a Aplicação

- **Login**: http://localhost:3000/login
- **Dashboard**: http://localhost:3000/dashboard (requer autenticação)

---

## 🎯 Fluxo de Autenticação

```mermaid
graph TD
    A[Usuário acessa /login] --> B{Já autenticado?}
    B -->|Sim| C[Redireciona para /dashboard]
    B -->|Não| D[Mostra formulário de login]
    D --> E[Usuário preenche e-mail e senha]
    E --> F[Clica em Entrar]
    F --> G[Loading state ativado]
    G --> H{Credenciais válidas?}
    H -->|Sim| I[Supabase cria sessão]
    I --> J[Redireciona para /dashboard]
    H -->|Não| K[Mostra erro visual]
    K --> D
```

---

## 🛡️ Proteção de Rotas (Middleware)

O arquivo `middleware.ts` implementa:

1. **Refresh automático de sessão**: Mantém o usuário logado
2. **Redirecionamento inteligente**:
   - Usuário não autenticado → `/login`
   - Usuário autenticado tentando acessar `/login` → `/dashboard`
3. **Performance**: Não executa em arquivos estáticos

---

## 🎨 Componentes Visuais

### Card de Login

- **Logo**: Ícone `Building2` do Lucide React
- **Título**: "Kondo Admin"
- **Subtítulo**: "Gestão inteligente de condomínios"

### Inputs

- **E-mail**: Com ícone `Mail` e validação HTML5
- **Senha**: Com ícone `Lock` e type="password"
- **Estados**: Normal, Focus (ring azul), Disabled (cinza)

### Botão de Submit

- **Normal**: Azul com sombra
- **Hover**: Azul mais escuro
- **Loading**: Spinner animado + texto "Entrando..."
- **Disabled**: Azul claro, cursor not-allowed

### Alerta de Erro

- **Cor**: Vermelho suave (red-50 background)
- **Ícone**: `AlertCircle` do Lucide React
- **Animação**: Fade-in + slide-in from top
- **Conteúdo**: Título + mensagem de erro do Supabase

---

## 📱 Responsividade

| Breakpoint            | Comportamento                                  |
| --------------------- | ---------------------------------------------- |
| **Mobile** (< 640px)  | Card ocupa 100% da largura com padding lateral |
| **Tablet** (640px+)   | Card com largura máxima de 448px (max-w-md)    |
| **Desktop** (1024px+) | Mesma largura, centralizado verticalmente      |

---

## 🔒 Segurança Implementada

- ✅ **HTTPS Only**: Supabase requer conexão segura
- ✅ **HttpOnly Cookies**: Sessão armazenada de forma segura
- ✅ **CSRF Protection**: Tokens gerenciados pelo Supabase
- ✅ **RLS Policies**: Row Level Security no banco de dados
- ✅ **No Password Exposure**: Nunca exposto no client-side

---

## 🧪 Testando o Login

### Criar Usuário de Teste (via Supabase Dashboard)

1. Acesse **Authentication** → **Users**
2. Clique em **Add User** → **Create new user**
3. Preencha:
   - **Email**: `admin@condoplatform.com`
   - **Password**: `Admin@123456`
4. Clique em **Create user**

### Testar Login

1. Acesse http://localhost:3000/login
2. Preencha:
   - **E-mail**: `admin@condoplatform.com`
   - **Senha**: `Admin@123456`
3. Clique em **Entrar**
4. Você será redirecionado para `/dashboard`

---

## 🐛 Troubleshooting

### Erro: "Invalid login credentials"

**Causa**: E-mail ou senha incorretos  
**Solução**: Verifique as credenciais no Supabase Dashboard

### Erro: "Failed to fetch"

**Causa**: Variáveis de ambiente incorretas ou Supabase offline  
**Solução**:

1. Verifique `.env.local`
2. Teste a conexão: https://your-project.supabase.co/rest/v1/

### Redirecionamento não funciona

**Causa**: Middleware não está sendo executado  
**Solução**: Reinicie o servidor de desenvolvimento (`npm run dev`)

---

## 🎨 Customização

### Alterar Cores

Edite `tailwind.config.ts` para mudar a paleta de cores:

```typescript
theme: {
  extend: {
    colors: {
      primary: {
        50: '#eff6ff',
        // ... suas cores
      }
    }
  }
}
```

### Alterar Logo

Substitua o ícone `Building2` em `app/login/page.tsx`:

```typescript
import { YourIcon } from "lucide-react";

// No JSX:
<YourIcon className="w-8 h-8 text-white" />;
```

---

## 📚 Próximos Passos

- [ ] Implementar "Esqueci minha senha"
- [ ] Adicionar login com Google/GitHub
- [ ] Implementar 2FA (Two-Factor Authentication)
- [ ] Criar página de registro de novos usuários
- [ ] Adicionar rate limiting para prevenir brute force

---

## 🎯 Boas Práticas Aplicadas

✅ **Mobile-First Design**: Responsivo desde o início  
✅ **Type-Safety**: TypeScript em todo o código  
✅ **Error Handling**: Tratamento robusto de erros  
✅ **Loading States**: Feedback visual durante operações assíncronas  
✅ **Accessibility**: Labels, autocomplete, keyboard navigation  
✅ **Clean Code**: Código organizado e bem documentado  
✅ **Security by Design**: Proteção de rotas e dados sensíveis

---

**Desenvolvido com ❤️ para Kondo**
