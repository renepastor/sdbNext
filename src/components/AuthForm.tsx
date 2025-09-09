'use client'
import { useState } from 'react'
import { supabase } from '@/lib/supabaseClient'
import { useAuth } from "@/hooks/useAuth"

export default function AuthForm() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [loading, setLoading] = useState(false)


  const { user, userId, isAuthReady, handleLogin, handleSignUp, handleLogout, handleGuestLogin } = useAuth()

  async function signUp() {
    setLoading(true)
    const { error } = await supabase.auth.signUp({ email, password })
    setLoading(false)
    if (error) return alert(error.message)
    alert('Revisa tu email para confirmar.')
  }

  async function signIn() {
    setLoading(true)
    const { error, data } = await supabase.auth.signInWithPassword({ email, password })
    setLoading(false)
    if (error) return alert(error.message)
    location.href = '/promp'
  }

  async function signInWith(provider: 'google' | 'github') {
    const { error } = await supabase.auth.signInWithOAuth({ provider })
    if (error) alert(error.message)
  }

  return (
    <div className="space-y-3 bg-white p-4 rounded-md shadow-sm">
      <input className="w-full p-2 border rounded" placeholder="email" value={email} onChange={e => setEmail(e.target.value)} />
      <input className="w-full p-2 border rounded" placeholder="password" type="password" value={password} onChange={e => setPassword(e.target.value)} />
      <div className="flex gap-2">
        <button className="px-3 py-2 bg-indigo-600 text-white rounded" onClick={signIn} disabled={loading}>Ingresar</button>
        <button className="px-3 py-2 border rounded" onClick={signUp} disabled={loading}>Registrar</button>
      </div>
      <div className="flex gap-2">
        <button className="px-3 py-2 border rounded" onClick={() => signInWith('google')}>Google</button>
        <button className="px-3 py-2 border rounded" onClick={() => signInWith('github')}>GitHub</button>
      </div>
    </div>
  )
}
