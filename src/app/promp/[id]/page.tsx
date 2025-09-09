import { supabaseAdmin } from '@/lib/supabaseServer'


export default async function PrompDetail({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const { data } = await supabaseAdmin.from('tipos').select('*').eq('id', id).single()
  return (
    <div className="max-w-2xl">
      <h2 className="text-xl font-bold">{data?.nombre}</h2>
      <p className="text-sm text-slate-600">{data?.tipo}</p>
      <div className="mt-4 bg-white p-4 rounded shadow">{data?.promt}</div>
    </div>
  )
}
