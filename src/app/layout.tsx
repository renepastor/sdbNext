import './globals.css'
import React from 'react'

export const metadata = { title: 'Promp - Next + Supabase' }

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es">
      <body className="min-h-screen bg-slate-50 text-slate-900">
        <main className="container mx-auto p-4">{children}</main>
      </body>
    </html>
  )
}
