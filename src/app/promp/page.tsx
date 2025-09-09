'use client'

import dynamic from 'next/dynamic'
const PromptList = dynamic(() => import('@/components/PromptList'), { ssr: false })

export default function PrompPage() {
  return (
    <div>
      <h2 className="text-2xl font-semibold mb-4">Prompts</h2>
      <PromptList />
    </div>
  )
}
