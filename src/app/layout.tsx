import './globals.css'
import React from 'react'

export const metadata = { title: 'Promp - Next + Supabase' }

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es">
      <body className="">
        <main className="">{children}</main>
      </body>
    </html>
  )
}
