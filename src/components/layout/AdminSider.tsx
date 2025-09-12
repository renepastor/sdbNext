"use client";

import { useState } from "react";
import { Menu } from "lucide-react";
import * as LucideIcons from "lucide-react";
import Link from "next/link";

interface Permiso {
  uri: string;
  resourceOrder: number;
  resourceName: string;
  resourceIcon: string | null;
  moduleOrder: number;
  moduleName: string;
  moduleIcon: string | null;
  isMenu: boolean;
  id: string;
  canRead: boolean;
  canEdit: boolean;
  canDelete: boolean;
  canCreate: boolean;
  aplicationId: string;
}

interface AdminSiderProps {
  mode: "mobile" | "desktop";
  permisos?: Permiso[];
}

function getLucideIcon(iconName: string | null, className = "w-5 h-5 mr-2") {
  if (!iconName) return <Menu className={className} />;
  const IconComponent = (LucideIcons as any)[iconName];
  if (IconComponent) return <IconComponent className={className} />;
  return <Menu className={className} />;
}

export function AdminSider({ mode, permisos = [] }: AdminSiderProps) {
  const [sidebarOpen, setSidebarOpen] = useState(false);

  // Agrupar permisos por módulo y filtrar solo los que son menú y se pueden leer
  const modulos = permisos
    .filter(p => p.isMenu && p.canRead)
    .reduce((acc: Record<string, { moduleOrder: number; moduleIcon: string | null; recursos: Permiso[] }>, permiso) => {
      if (!acc[permiso.moduleName]) {
        acc[permiso.moduleName] = {
          moduleOrder: permiso.moduleOrder,
          moduleIcon: permiso.moduleIcon,
          recursos: [],
        };
      }
      acc[permiso.moduleName].recursos.push(permiso);
      return acc;
    }, {});

  // Ordenar módulos y recursos
  const modulosOrdenados = Object.entries(modulos)
    .sort((a, b) => a[1].moduleOrder - b[1].moduleOrder)
    .map(([moduleName, { moduleIcon, recursos }]) => ({
      moduleName,
      moduleIcon,
      recursos: recursos.sort((a, b) => a.resourceOrder - b.resourceOrder),
    }));

  const menu = (
    <nav className="flex flex-col gap-2 h-[calc(100vh-70px)]">
      {modulosOrdenados.map(modulo => (
        <details key={modulo.moduleName} className="group">
          <summary className="font-semibold text-primary cursor-pointer py-2 px-2 rounded hover:bg-accent flex items-center gap-2">
            {getLucideIcon(modulo.moduleIcon, "w-5 h-5 mr-2")}
            {modulo.moduleName}
          </summary>
          <ul className="pl-4 flex flex-col gap-1">
            {modulo.recursos.map(recurso => (
              <li key={recurso.id}>
                <Link
                  href={recurso.uri}
                  className="block py-1 px-2 hover:bg-accent flex items-center gap-2"
                  onClick={() => setSidebarOpen(false)}
                >
                  {getLucideIcon(recurso.resourceIcon, "w-4 h-4 mr-2")}
                  {recurso.resourceName}
                </Link>
              </li>
            ))}
          </ul>
        </details>
      ))}
    </nav>
  );

  if (mode === "desktop") {
    return (
      <aside className="w-64 bg-gradient-to-br from-primary/10 to-secondary/20 flex-col gap-4 h-full hidden md:flex border-border border-b">
        {menu}
      </aside>
    );
  }

  // Modo móvil (sidebar flotante)
  return (
    <>
      {/* Botón hamburguesa solo en móvil */}
      <button
        className="md:hidden mr-2 p-2 rounded hover:bg-accent focus:outline-none"
        onClick={() => setSidebarOpen(true)}
        aria-label="Abrir menú"
      >
        <Menu className="w-6 h-6 text-primary" />
      </button>

      {/* Sidebar móvil flotante */}
      {sidebarOpen && (
        <div className="fixed inset-0 z-40 flex">
          {/* Fondo semitransparente */}
          <div
            className="fixed inset-0 bg-black/40 backdrop-blur-sm"
            onClick={() => setSidebarOpen(false)}
            aria-label="Cerrar menú"
          />
          {/* Sidebar */}
          <aside className="relative z-50 w-64 max-w-full h-full bg-black bg-opacity-50 from-primary/10 to-secondary/20 flex flex-col py-2 gap-4 animate-slide-in-left shadow-xl">
            {menu}
          </aside>
        </div>
      )}
    </>
  );
} 