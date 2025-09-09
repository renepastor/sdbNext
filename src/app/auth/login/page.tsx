'use client'
import dynamic from 'next/dynamic'
const AuthForm = dynamic(() => import('@/components/AuthForm'), { ssr: false })

export default function LoginPage() {
  return (
    <div className="max-w-md mx-auto mt-12">
      <h2 className="text-2xl font-semibold mb-4">Inicia sesión o regístrate</h2>
      <AuthForm />
    </div>
  )
}
