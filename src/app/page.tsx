import Link from 'next/link'

export default function Home() {
  
  return (
    <div className="space-y-6">
      <h1 className="text-3xl font-bold">Promp - Admin</h1>
      <div className="flex gap-4">
        <Link href="/auth/login" className="btn">Iniciar sesión</Link>
        <Link href="/promp" className="btn">Ver Prompts</Link>
      </div>
    </div>
  )
}
