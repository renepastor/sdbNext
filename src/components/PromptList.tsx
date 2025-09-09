'use client'
import React, { useEffect, useState } from 'react'
import { PrompTipo } from '@/types/db'
import PromptCard from './PromptCard'
import Filters from './Filters'
import Pagination from './Pagination'

export default function PromptList() {
  const [items, setItems] = useState<PrompTipo[]>([])
  const [page, setPage] = useState(1)
  const [per] = useState(8)
  const [q, setQ] = useState('')
  const [tipo, setTipo] = useState('')
  const [total, setTotal] = useState(0)
  const [loading, setLoading] = useState(false)

  async function fetchPage() {
    setLoading(true)
    const params = new URLSearchParams({ page: String(page), per: String(per) })
    if (q) params.set('q', q)
    if (tipo) params.set('tipo', tipo)
    const res = await fetch(`/api/promp?${params.toString()}`)
    const json = await res.json()
    setItems(json.data || [])
    setTotal(json.count || (json.data?.length ?? 0))
    setLoading(false)
  }

  useEffect(() => { fetchPage() }, [page, q, tipo])

  async function handleDelete(id:number) {
    if (!confirm('Eliminar prompt?')) return
    await fetch(`/api/promp?id=${id}`, { method: 'DELETE' })
    fetchPage()
  }

  function handleEdit(id:number) {
    location.href = `/promp/${id}`
  }

  return (
    <div>
      <div className="mb-4"><Filters q={q} setQ={setQ} tipo={tipo} setTipo={setTipo} /></div>
      {loading ? <div>Cargando...</div> : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {items.map(i => <PromptCard key={i.id} item={i} onEdit={handleEdit} onDelete={handleDelete} />)}
        </div>
      )}
      <div className="mt-4"><Pagination page={page} total={total} per={per} onChange={setPage} /></div>
    </div>
  )
}
