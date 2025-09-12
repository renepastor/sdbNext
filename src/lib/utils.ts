import { type ClassValue, clsx } from "clsx"
import { twMerge } from "tailwind-merge"
import { parseISO, format } from 'date-fns';

export const DateFormatter = ({ dateString }:any) => {
  if (!dateString) {
    return null;
  }
  
  const date = parseISO(dateString);
  
  // Usa la cadena de formato 'dd/MM/yyyy' directamente
  const formattedDate = format(date, 'dd/MM/yyyy');

  return formattedDate;
};


export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

/**
 * Extrae el módulo URI desde la URL del navegador para usar en permisos
 * 
 * Ejemplos:
 * - http://192.168.56.1:3001/companyAccounts => "companyAccounts"
 * - http://192.168.56.1:3001/companyAccounts?para=23&asda=22 => "companyAccounts"
 * - http://192.168.56.1:3001/peso/companyAccounts?para=23&asda=22 => "peso/companyAccounts"
 * 
 * @param pathname - El pathname de usePathname() de Next.js
 * @param fallback - Valor por defecto si no se puede extraer el módulo
 * @returns El módulo URI para usar en permisos
 */
export function getUriModule(pathname: string, fallback: string = ''): string {
  // Dividir el pathname y filtrar elementos vacíos
  const segments = pathname.split('/').filter(Boolean);
  
  // Si no hay segmentos, usar fallback
  if (segments.length === 0) {
    return fallback;
  }
  
  // Si hay más de un segmento, unir desde el segundo en adelante
  // Esto maneja casos como /peso/companyAccounts -> peso/companyAccounts
  if (segments.length > 1) {
    return segments.slice(1).join('/');
  }
  
  // Si solo hay un segmento, devolverlo
  // Esto maneja casos como /companyAccounts -> companyAccounts
  return segments[0] || fallback;
} 

export function toCamelCase(obj: any) {
  if (typeof obj !== 'object' || obj === null) {
    return obj;
  }
  if (Array.isArray(obj)) {
    return obj.map(item => toCamelCase(item));
  }
  return Object.fromEntries(
    Object.entries(obj).map(([key, value]) => {
      const newKey = key.replace(/_([a-z])/g, (_, letter) => letter.toUpperCase());
      return [newKey, toCamelCase(value)];
    })
  );
}