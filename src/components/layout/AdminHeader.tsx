'use client'
import Image from "next/image";
import { Bell, UserCircle } from "lucide-react";
import { ThemeToggle } from "@/components/theme-toggle";
import { AdminSider } from "@/components/layout/AdminSider";
import { useCompanyData } from "@/hooks/useCompanyData";

export function AdminHeader({ permisos = [] }: any) {
  const { companyData, getParamValue, loading } = useCompanyData();
  
  // Validar y obtener el logo de la empresa
  const rawLogo = getParamValue('logo');
  const rawBackgroundColor = getParamValue('bgColor');
  const rawTextColor = getParamValue('textColor');
  const companyLogo = rawLogo && rawLogo.trim() !== '' ? rawLogo : '/img/logo.png';
  const companyName = companyData?.name || 'ProFES Admin';
  
  return (
    <header style={{ backgroundColor: rawBackgroundColor || '#000000', color: rawTextColor || '#ffffff' }} className="flex items-center justify-between px-4 py-2 bg-background shadow-sm sticky top-0 z-30">
      <div className="flex items-center gap-3">
        {/* Botón y sidebar móvil */}
        <AdminSider mode="mobile" permisos={permisos} />
        <div style={{ color: rawTextColor || '#ffffff' }} className="w-12 h-12 rounded-full flex items-center justify-center overflow-hidden">
          {!loading && (
          <Image 
            src={companyLogo} 
            width={48} 
            height={48} 
            alt={`Logo ${companyName}`}
            className="object-cover"
            onError={(e) => {
              const target = e.target as HTMLImageElement;
              target.src = '/img/logo.png';
            }}
          />
        )}
        </div>
        <span style={{ color: rawTextColor || '#ffffff' }} className="text-xl font-bold text-foreground hidden sm:block">
          {!loading ? companyName : ':::.....'}
        </span>
      </div>
      <div className="flex items-center gap-4">
        <ThemeToggle />
        <button style={{ color: rawTextColor || '#ffffff' }} className="relative p-2 rounded-full hover:bg-accent transition-colors">
          <Bell style={{ color: rawTextColor || '#ffffff' }} className="w-6 h-6 text-muted-foreground" />
          <span className="absolute top-1 right-1 w-2 h-2 bg-red-500 rounded-full animate-pulse" />
        </button>
        <button className="flex items-center gap-2 p-2 rounded-full hover:bg-accent transition-colors">
          <UserCircle style={{ color: rawTextColor || '#ffffff' }} className="w-7 h-7 text-primary" />
          <span style={{ color: rawTextColor || '#ffffff' }} className="hidden md:block text-sm font-medium text-foreground">Mi Perfil</span>
        </button>
      </div>
    </header>
  );
} 