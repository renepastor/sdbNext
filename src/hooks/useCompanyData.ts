'use client';

import { useState, useEffect } from 'react';

interface CompanyParam {
  paramKey: string;
  paramValue: string;
}

interface CompanyData {
  id: string;
  name: string;
  entityId:string;
  paramConfig?: {
    nodes: CompanyParam[];
  };
}

export function useCompanyData() {
  const [companyData, setCompanyData] = useState<CompanyData | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Cargar datos de la empresa desde localStorage al montar el componente
    const loadCompanyData = () => {
      try {
        const storedCompany = localStorage.getItem('selectedCompany');
        if (storedCompany) {
          const parsedCompany = JSON.parse(storedCompany);
          setCompanyData(parsedCompany);
        }
      } catch (error) {
        console.error('Error al cargar datos de empresa desde localStorage:', error);
      } finally {
        setLoading(false);
      }
    };

    loadCompanyData();
  }, []);

  // Función para obtener un parámetro específico por su clave
  const getParamValue = (paramKey: string): string | null => {
    if (!companyData?.paramConfig?.nodes) return null;
    
    const param = companyData.paramConfig.nodes.find(
      node => node.paramKey === paramKey
    );
    
    return param?.paramValue || null;
  };

  // Función para actualizar los datos de la empresa
  const updateCompanyData = (newCompanyData: CompanyData) => {
    setCompanyData(newCompanyData);
    localStorage.setItem('selectedCompany', JSON.stringify(newCompanyData));
  };

  // Función para limpiar los datos de la empresa
  const clearCompanyData = () => {
    setCompanyData(null);
    localStorage.removeItem('selectedCompany');
  };

  return {
    companyData,
    loading,
    getParamValue,
    updateCompanyData,
    clearCompanyData
  };
}
