# Kondo Platform - Web Admin

Sistema de gestão para condomínios construído com Next.js 16, React 19, Supabase e Tailwind CSS 4.

## 🚀 Tech Stack

- **Framework**: Next.js 16 (App Router)
- **UI**: React 19.2.0
- **Styling**: Tailwind CSS 4
- **Database/Auth**: Supabase
- **Language**: TypeScript
- **Icons**: Lucide React

## 📁 Estrutura do Projeto

```
web/
├── app/              # Next.js App Router pages
├── components/       # Componentes React reutilizáveis
├── database/         # Migrations e schemas do Supabase
├── docs/             # Documentação do projeto
├── lib/              # Utilitários e helpers
├── public/           # Assets estáticos
├── scripts/          # Scripts de automação
├── styles/           # Estilos globais
├── types/            # TypeScript types
└── utils/            # Funções utilitárias
```

## 🛠️ Setup

### Pré-requisitos

- Node.js 20+
- npm ou yarn
- Supabase CLI (opcional para desenvolvimento local)

### Instalação

```bash
# Instalar dependências
npm install

# Configurar variáveis de ambiente
cp .env.local.example .env.local
# Edite .env.local com suas credenciais do Supabase

# Gerar tipos do Supabase
npm run types:generate

# Rodar em desenvolvimento
npm run dev
```

## 📚 Documentação

- [Setup do Supabase](./docs/SUPABASE_SETUP.md)
- [Página de Login](./docs/LOGIN.md)

## 🔐 Segurança

- Row Level Security (RLS) habilitado em todas as tabelas
- Multi-tenancy estrito
- Autenticação via Supabase Auth
- Middleware de proteção de rotas

## 📝 Scripts Disponíveis

```bash
npm run dev          # Desenvolvimento
npm run build        # Build de produção
npm run start        # Rodar produção
npm run lint         # Lint do código
```

## 🤝 Contribuindo

Este é um projeto privado. Entre em contato com o time para contribuir.

## 📄 Licença

Proprietary - © 2025 Kondo Platform
