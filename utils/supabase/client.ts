import { createBrowserClient } from "@supabase/ssr";
import { Database } from "@/types/supabase";

/**
 * Cria um cliente Supabase otimizado para Client Components (Next.js App Router)
 *
 * Features:
 * - Browser-safe: Usa localStorage para persistência
 * - Type-safe: Tipado com Database do schema
 * - Singleton pattern: Reutiliza a mesma instância
 *
 * @returns Supabase client instance para Client Components
 */
export const createClient = () => {
  return createBrowserClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  );
};
