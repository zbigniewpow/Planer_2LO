import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseAnonKey) {
  console.warn(
    'Brak zmiennych VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY — uzupełnij plik .env (patrz .env.example).',
  )
}

// Tabele Planera leżą w osobnym schemacie „planer” (baza współdzielona z innym projektem).
export const DB_SCHEMA = 'planer'

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  db: { schema: DB_SCHEMA },
})
