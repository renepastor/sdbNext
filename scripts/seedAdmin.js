/**
 * Seed script to create an admin user and initial prompts.
 * Usage:
 * 1) Fill .env.example -> .env (or set env vars)
 * 2) node scripts/seedAdmin.js
 */
import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
dotenv.config()

const url = process.env.NEXT_PUBLIC_SUPABASE_URL
const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY
if (!url || !serviceKey) {
  console.error('Set NEXT_PUBLIC_SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in env')
  process.exit(1)
}

const supabase = createClient(url, serviceKey)
/*
const supabasePront = createClient(url, serviceKey, {
  db: { schema: 'promp' },
})

const supabaseAcces = createClient(url, serviceKey, {
  db: { schema: 'accesos' },
})*/

async function run(){
  const email = 'adm@correo.com'
  const password = 'pas123'
  // create user (admin)
  const { data: user, error: createErr } = await supabase.auth.admin.createUser({
    email, password, email_confirm: true
  })
  if (createErr) {
    console.error('create user error', createErr)
  } else {
    console.log('created user', user?.id)
    const { error: roleErr } = await supabase.from('roles').insert([{ user_id: user.id, role: 'admin' }])
    if (roleErr) console.error('role err', roleErr)
    else console.log('assigned admin role')
  }

  // seed prompts
  
  const prompts = [
    { tipo: 'chart', nombre: 'Bar básica', descripcion: 'Plantilla para graficas de barras', promt: 'Genera una grafica de barras con...' },
    { tipo: 'chart', nombre: 'Line avanzado', descripcion: 'Plantilla para line charts', promt: 'Genera una grafica de lineas con...' },
    { tipo: 'text', nombre: 'Summarizer', descripcion: 'Resumen automatico', promt: 'Resume el texto en 3 puntos...' }
  ]
  const { error: insertErr } = await supabase.from('tipos').insert(prompts)
  if (insertErr) console.error('seed insert error', insertErr)
  else console.log('seed inserted')
}

run().catch(console.error)
