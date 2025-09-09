'use client'
import { PrompTipo } from '@/types/db'

export default function PromptCard({ item, onEdit, onDelete }: { item: PrompTipo; onEdit: (id:number)=>void; onDelete: (id:number)=>void }) {
  return (
    <div className="bg-white p-4 rounded shadow-sm">
      <div className="flex justify-between items-start">
        <div>
          <h3 className="text-lg font-semibold">{item.nombre}</h3>
          <p className="text-sm text-slate-500">{item.tipo}</p>
        </div>
        <div className="flex gap-2">
          <button className="px-2 py-1 border rounded" onClick={() => onEdit(item.id)}>Editar</button>
          <button className="px-2 py-1 border rounded" onClick={() => onDelete(item.id)}>Eliminar</button>
        </div>
      </div>
      <p className="mt-3 text-sm text-slate-700">{item.descripcion}</p>
    </div>
  )
}
