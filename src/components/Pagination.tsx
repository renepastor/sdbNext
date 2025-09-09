'use client'
import React from 'react'

export default function Pagination({ page, total, per, onChange }: { page:number; total:number; per:number; onChange:(p:number)=>void }) {
  const pages = Math.max(1, Math.ceil(total / per))
  return (
    <div className="flex gap-2 items-center">
      <button onClick={() => onChange(Math.max(1, page-1))} className="px-2 py-1 border rounded">Anterior</button>
      <div> {page} / {pages}</div>
      <button onClick={() => onChange(Math.min(pages, page+1))} className="px-2 py-1 border rounded">Siguiente</button>
    </div>
  )
}
