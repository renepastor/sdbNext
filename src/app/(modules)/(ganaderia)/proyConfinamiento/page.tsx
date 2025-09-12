"use client";
import React, { useState, useEffect } from 'react';
import { supabase } from '@/lib/supabaseClient'

// Asume que el cliente de Supabase ya está inicializado y disponible.
// Por ejemplo, en un proyecto Next.js, se podría inicializar de esta manera:
// import { createClient } from '@supabase/supabase-js'
// const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL
// const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
// export const supabase = createClient(supabaseUrl, supabaseAnonKey)
// O a través de una función de servidor de Next.js.

//const supabase = typeof window !== 'undefined' ? window.supabase : null;

// Un componente auxiliar para formatear los números a moneda
const formatCurrency = (number) => {
  return new Intl.NumberFormat('es-BO', {
    style: 'currency',
    currency: 'BOB', // Moneda Boliviana
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(number);
};

const ReporteDetallado = ({ reportData, financialSummary }) => {
  const [activeTab, setActiveTab] = useState('summary');

  return (
    <div className="bg-white rounded-xl shadow-lg p-6 mt-6 w-full max-w-4xl mx-auto">
      <div className="flex justify-center mb-6 border-b border-gray-200">
        <button
          onClick={() => setActiveTab('summary')}
          className={`py-2 px-4 font-semibold text-lg ${activeTab === 'summary' ? 'text-indigo-600 border-b-2 border-indigo-600' : 'text-gray-500 hover:text-gray-800'}`}
        >
          Resumen Financiero
        </button>
        <button
          onClick={() => setActiveTab('details')}
          className={`py-2 px-4 font-semibold text-lg ${activeTab === 'details' ? 'text-indigo-600 border-b-2 border-indigo-600' : 'text-gray-500 hover:text-gray-800'}`}
        >
          Detalle de Costos
        </button>
      </div>

      {activeTab === 'summary' && financialSummary && (
        <div className="grid md:grid-cols-2 gap-4 text-gray-700">
          <div className="bg-gray-100 p-4 rounded-lg shadow-sm">
            <h4 className="font-bold text-gray-800">Ingresos y Utilidad</h4>
            <p>Ingresos Totales: <span className="font-bold text-green-600">{formatCurrency(financialSummary.ingresos_totales)}</span></p>
            <p>Utilidad Neta: <span className="font-bold text-green-600">{formatCurrency(financialSummary.utilidad_neta)}</span></p>
          </div>
          <div className="bg-gray-100 p-4 rounded-lg shadow-sm">
            <h4 className="font-bold text-gray-800">Costos</h4>
            <p>Inversión: <span className="text-red-500">{formatCurrency(financialSummary.costo_total_inversion)}</span></p>
            <p>Insumos: <span className="text-red-500">{formatCurrency(financialSummary.costo_total_insumos)}</span></p>
            <p>Operación Fija: <span className="text-red-500">{formatCurrency(financialSummary.costo_total_fijo_operacion)}</span></p>
            <p>Operación Variable: <span className="text-red-500">{formatCurrency(financialSummary.costo_total_variable_operacion)}</span></p>
          </div>
        </div>
      )}

      {activeTab === 'details' && reportData && (
        <div className="space-y-6">
          {['Insumos', 'Inversión', 'Operación'].map((type) => {
            const items = reportData.filter(item => item.tipo_costo === type);
            if (items.length === 0) return null;

            return (
              <div key={type} className="bg-gray-50 rounded-lg p-4 shadow-inner">
                <h4 className="font-bold text-xl mb-4 text-indigo-700">{type}</h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                  {items.map((item, index) => (
                    <div key={index} className="bg-white rounded-lg shadow-sm p-4 border border-gray-200">
                      <p className="font-medium text-gray-900">{item.nombre}</p>
                      <p className="text-sm text-gray-600">{formatCurrency(item.costo_total)}</p>
                    </div>
                  ))}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};

export default function App() {
  const [projections, setProjections] = useState([]);
  const [selectedProjectionId, setSelectedProjectionId] = useState(null);
  const [reportData, setReportData] = useState(null);
  const [financialSummary, setFinancialSummary] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  // Efecto para cargar la lista de proyecciones al montar el componente
  useEffect(() => {
    const fetchProjections = async () => {
      if (!supabase) {
        setError("Error: Supabase client no está disponible.");
        return;
      }
      setLoading(true);
      setError(null);
      try {
        const { data, error } = await supabase.from('proyecciones').select('id, nombre_proyeccion, region');
        if (error) throw error;
        setProjections(data);
      } catch (err) {
        console.error('Error al cargar proyecciones:', err);
        setError('No se pudieron cargar las proyecciones. Por favor, intente de nuevo más tarde.');
      } finally {
        setLoading(false);
      }
    };
    fetchProjections();
  }, []);

  // Efecto para cargar el reporte detallado cuando se selecciona una proyección
  useEffect(() => {
    const fetchReport = async () => {
      if (!selectedProjectionId || !supabase) return;
      setLoading(true);
      setError(null);
      setReportData(null);
      setFinancialSummary(null);

      try {
        // Llamada a la función para el resumen financiero
        const { data: summaryData, error: summaryError } = await supabase.rpc('generar_proyeccion_completa_dinamica', {
          p_proyeccion_id: selectedProjectionId,
        });
        if (summaryError) throw summaryError;
        setFinancialSummary(summaryData[0]);

        // Llamada a la función para el reporte detallado
        const { data: detailedData, error: detailedError } = await supabase.rpc('obtener_reporte_detallado', {
          p_proyeccion_id: selectedProjectionId,
        });
        if (detailedError) throw detailedError;
        setReportData(detailedData);

      } catch (err) {
        console.error('Error al cargar el reporte:', err);
        setError('No se pudo generar el reporte detallado. Verifique la configuración de la base de datos.');
      } finally {
        setLoading(false);
      }
    };
    fetchReport();
  }, [selectedProjectionId]);

  return (
    <div className="bg-gray-100 min-h-screen font-sans antialiased text-gray-800 p-4 sm:p-8 flex flex-col items-center">
      <h1 className="text-3xl sm:text-4xl font-extrabold text-indigo-800 text-center mt-4 mb-8">Panel de Proyecciones Ganaderas</h1>

      <div className="w-full max-w-4xl bg-white rounded-xl shadow-lg p-6">
        <h2 className="text-2xl font-bold mb-4 text-center">Seleccione una Proyección</h2>
        
        {loading && <p className="text-center text-indigo-600 my-4">Cargando...</p>}
        {error && <p className="text-center text-red-500 my-4">{error}</p>}
        
        {!loading && !error && (
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4">
            {projections.map((proj) => (
              <div
                key={proj.id}
                onClick={() => setSelectedProjectionId(proj.id)}
                className={`
                  p-5 rounded-lg border-2 cursor-pointer transition-all duration-300 ease-in-out
                  ${selectedProjectionId === proj.id ? 'bg-indigo-100 border-indigo-500 shadow-md transform scale-105' : 'bg-gray-50 border-gray-200 hover:bg-gray-100 hover:shadow-sm'}
                `}
              >
                <h3 className="font-semibold text-lg text-indigo-700">{proj.nombre_proyeccion}</h3>
                <p className="text-sm text-gray-600 mt-1">Región: {proj.region}</p>
              </div>
            ))}
          </div>
        )}
      </div>

      {selectedProjectionId && (
        <ReporteDetallado reportData={reportData} financialSummary={financialSummary} />
      )}
    </div>
  );
}
