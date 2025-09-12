import type { Metadata } from "next";
import { AdminSider } from "@/components/layout/AdminSider";
import { AdminHeader } from "@/components/layout/AdminHeader";
import { createServerComponentClient } from '@supabase/auth-helpers-nextjs'
import { cookies } from 'next/headers';
import { toCamelCase } from "@/lib/utils"

export const metadata: Metadata = {
  title: "ProFES - Plataforma de Recursos para la Federación de Educación Sindical",
  description: "Plataforma integral de recursos educativos y administrativos para la federación de educación sindical",
  keywords: "educación, sindical, recursos, federación, plataforma",
  authors: [{ name: "ProFES Team" }],
};

export const viewport = {
  width: "device-width",
  initialScale: 1,
};

export default async function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const APP_ID = process.env.NEXT_PUBLIC_ID_APP;
  const supabase = createServerComponentClient({ cookies });
  let permisos = [];
  try {
    const { error, data } = await supabase.from('vw_permiso').select('*').eq('aplication_id', APP_ID);
    if (error) {
      throw error;
    }
    
    permisos = toCamelCase(data);
  } catch (error) {
    console.error('Error al obtener permisos en AdminLayout:', error);
  }

  return (
    <div className="h-full overflow-x-hidden">
      {/* Header superior */}
      <AdminHeader permisos={permisos} />
      {/* Layout principal */}
      <div className="flex min-h-[calc(100vh-70px)]">
        {/* Menú lateral escritorio */}
        <AdminSider mode="desktop" permisos={permisos} />
        {/* Contenido principal */}
        <section className="bg-[url('/img/fondo.png')] bg-cover bg-center shadow-[inset_0_1px_8px_rgba(12,13,25,0.6)] mt-0 flex-1 flex flex-wrap justify-center overflow-x-auto w-full">
          {children}
        </section>
      </div>
    </div>
  );
}
