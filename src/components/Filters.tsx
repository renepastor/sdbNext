'use client'
import React from 'react'

export default function Filters({ q, setQ, tipo, setTipo }: { q: string; setQ: (v:string)=>void; tipo: string; setTipo: (v:string)=>void }) {
  return (
    <div className="flex gap-2 items-center">
      <input value={q} onChange={e => setQ(e.target.value)} placeholder="Buscar por nombre..." className="p-2 border rounded" />
      <select value={tipo} onChange={e => setTipo(e.target.value)} className="p-2 border rounded">
        <option value="">Todos</option>
        <option value="chart">Chart</option>
        <option value="text">Text</option>
      </select>
    </div>
  )
}
