'use client';

import { useState, useEffect } from 'react';
import { Button } from "@/components/ui/button";
import { useToast } from "@/hooks/use-toast";
import { useRouter } from "next/navigation";
import { Building2, Check } from "lucide-react";

interface Company {
    entityId: string,
    entity: {
        id: string;
        entityId: string;
        name: string;
        paramConfig?: any;
    }
}

interface CompanyConfigHandlerProps {
  companies: Company[];
  onConfigurationComplete: () => void;
}

export function SelectCompany({ companies, onConfigurationComplete }: CompanyConfigHandlerProps) {
  const [selectedCompany, setSelectedCompany] = useState<Company | null>(null);
  const [loading, setLoading] = useState(false);
  const [showSelector, setShowSelector] = useState(false);
  const { toast } = useToast();
  const router = useRouter();

  useEffect(() => {
    if (companies.length === 1) {
      // Si solo hay una empresa, la activamos automáticamente
      activateCompany(companies[0]);
    } else if (companies.length > 1) {
      // Si hay múltiples empresas, mostramos el selector
      setShowSelector(true);
    }
  }, [companies]);

  const activateCompany = async (company: Company) => {
    setLoading(true);
    try {
        setSelectedCompany(company);
        company.entity.entityId = company.entityId; // encriptar posteriormente
        localStorage.setItem('selectedCompany', JSON.stringify(company.entity));
        toast({
          title: 'Empresa activada',
          description: `Se ha configurado correctamente la empresa: ${company.entity.name}`,
          variant: 'default',
        });
        onConfigurationComplete();
    } catch (error) {
      toast({
        title: 'Error de conexión',
        description: 'No se pudo conectar con el servidor',
        variant: 'destructive',
      });
    } finally {
      setLoading(false);
    }
  };

  const handleCompanySelection = (company: Company) => {
    activateCompany(company);
  };

  // Si no hay empresas, no mostramos nada
  if (companies.length === 0) {
    return null;
  }

  // Si solo hay una empresa y ya se está procesando, mostramos un mensaje
  if (companies.length === 1 && !showSelector) {
    return (
      <div className="text-center py-4">
        <div className="flex items-center justify-center space-x-2">
          <Building2 className="w-5 h-5 text-blue-600" />
          <span className="text-sm text-gray-600">
            Configurando empresa: {companies[0].name}...
          </span>
        </div>
      </div>
    );
  }

  // Si hay múltiples empresas, mostramos el selector
  if (showSelector) {
    return (
      <div className="bg-white p-6 rounded-lg shadow-lg border max-w-md mx-auto">
        <div className="text-center mb-4">
          <Building2 className="w-8 h-8 text-blue-600 mx-auto mb-2" />
          <h3 className="text-lg font-semibold text-gray-800">
            Seleccionar Empresa
          </h3>
          <p className="text-sm text-gray-600">
            Tienes acceso a múltiples empresas. Selecciona una para continuar.
          </p>
        </div>

        <div className="space-y-3">
          
          {companies.map((company) => (
            
            <button
              key={company?.entity?.id}
              onClick={() => handleCompanySelection(company)}
              disabled={loading}
              className="w-full p-3 text-left border rounded-lg hover:bg-gray-50 hover:border-blue-300 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <div className="flex items-center justify-between">
                <div>
                  <div className="">
                    {company?.entity?.name}
                  </div>
                  {company?.entity?.paramConfig && (
                    <div className="text-xs text-gray-500 mt-1">
                      Configuración disponible
                    </div>
                  )}
                </div>
                {selectedCompany?.entity?.id === company?.entity?.id && (
                  <Check className="w-5 h-5 text-green-600" />
                )}
              </div>
            </button>
          ))}
        </div>

        {loading && (
          <div className="text-center mt-4">
            <div className="text-sm text-gray-600">
              Activando empresa seleccionada...
            </div>
          </div>
        )}
      </div>
    );
  }

  return null;
}
