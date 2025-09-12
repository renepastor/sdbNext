"use client";
import React, { useState } from 'react';
import { BarChart as FaChartBar, CogIcon as FaCog, LampCeiling as FaSeedling, ArrowLeft as FaArrowLeft } from 'lucide-react';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';

// Data for the mockups, based on the provided CSVs
const data = {
  dashboard: {
    totalInvestment: 4699831, // Sum of investments from both projects
    totalProductionCost: 7270435.281, // Sum of production costs from both projects
    cattleProject: {
      title: 'Engorde Bovino',
      investment: 3233331,
      productionCost: 4121934.93,
      van: 2671707.22,
      details: {
        investment: [
          { name: 'Infraestructura', value: 2132132 },
          { name: 'Equipos y Maquinarias', value: 913885 },
          { name: 'Otros', value: 187314 }, // Remaining part
        ],
        production: [
          { name: 'Insumos', value: 4000384.93 },
          { name: 'Operación', value: 121550 },
        ],
      },
    },
    plantProject: {
      title: 'Planta de Alimento',
      investment: 1466500,
      productionCost: 3148500.35,
      van: -375983.80,
      details: {
        investment: [
          { name: 'Infraestructura', value: 546000 },
          { name: 'Equipos y Maquinarias', value: 431170 },
          { name: 'Otros', value: 489330 }, // Remaining part
        ],
        production: [
          { name: 'Insumos', value: 2944100.35 },
          { name: 'Operación', value: 204400 },
        ],
      },
    },
  },
};

// Main App component
const App = () => {
  const [activeScreen, setActiveScreen] = useState('dashboard');
  
  // Renders the main dashboard view
  const Dashboard = () => (
    <div className="p-4 sm:p-8 space-y-8">
      <h1 className="text-3xl sm:text-4xl font-extrabold text-gray-900 text-center">Resumen de Proyectos</h1>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {/* Card for total investment */}
        <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200">
          <div className="flex items-center space-x-4">
            <div className="bg-blue-100 p-3 rounded-full text-blue-600">
              <FaChartBar size={24} />
            </div>
            <div>
              <p className="text-sm text-gray-500">Inversión Total</p>
              <p className="text-2xl font-bold text-gray-800">Bs. {data.dashboard.totalInvestment.toLocaleString()}</p>
            </div>
          </div>
        </div>
        {/* Card for total production cost */}
        <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200">
          <div className="flex items-center space-x-4">
            <div className="bg-red-100 p-3 rounded-full text-red-600">
              <FaSeedling size={24} />
            </div>
            <div>
              <p className="text-sm text-gray-500">Costo de Producción Total</p>
              <p className="text-2xl font-bold text-gray-800">Bs. {data.dashboard.totalProductionCost.toLocaleString()}</p>
            </div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Card for Cattle Project */}
        <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200 cursor-pointer transition-transform transform hover:scale-105" onClick={() => setActiveScreen('cattle')}>
          <div className="flex items-center justify-between">
            <h2 className="text-xl font-semibold text-gray-800">{data.dashboard.cattleProject.title}</h2>
            <FaCog className="text-green-500" size={32} />
          </div>
          <div className="mt-4 space-y-2">
            <p className="text-gray-600">Inversión: <span className="font-bold text-green-700">Bs. {data.dashboard.cattleProject.investment.toLocaleString()}</span></p>
            <p className="text-gray-600">Costo de Producción: <span className="font-bold text-green-700">Bs. {data.dashboard.cattleProject.productionCost.toLocaleString()}</span></p>
            <p className="text-gray-600">VAN: <span className="font-bold text-green-700">Bs. {data.dashboard.cattleProject.van.toLocaleString()}</span></p>
          </div>
        </div>
        
        {/* Card for Feed Plant Project */}
        <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200 cursor-pointer transition-transform transform hover:scale-105" onClick={() => setActiveScreen('plant')}>
          <div className="flex items-center justify-between">
            <h2 className="text-xl font-semibold text-gray-800">{data.dashboard.plantProject.title}</h2>
            <FaSeedling className="text-yellow-500" size={32} />
          </div>
          <div className="mt-4 space-y-2">
            <p className="text-gray-600">Inversión: <span className="font-bold text-yellow-700">Bs. {data.dashboard.plantProject.investment.toLocaleString()}</span></p>
            <p className="text-gray-600">Costo de Producción: <span className="font-bold text-yellow-700">Bs. {data.dashboard.plantProject.productionCost.toLocaleString()}</span></p>
            <p className="text-gray-600">VAN: <span className={`font-bold ${data.dashboard.plantProject.van > 0 ? 'text-green-700' : 'text-red-700'}`}>Bs. {data.dashboard.plantProject.van.toLocaleString()}</span></p>
          </div>
        </div>
      </div>
    </div>
  );

  // Renders the detailed view for a specific project
  const ProjectDetail = ({ project }) => (
    <div className="p-4 sm:p-8 space-y-8">
      {/* Back button */}
      <div className="flex items-center space-x-4">
        <button onClick={() => setActiveScreen('dashboard')} className="flex items-center text-blue-600 hover:text-blue-800 transition-colors">
          <FaArrowLeft className="mr-2" />
          <span>Volver al Resumen</span>
        </button>
      </div>

      <h1 className="text-3xl sm:text-4xl font-extrabold text-gray-900 text-center">{project.title}</h1>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {/* Investment section */}
        <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200">
          <h2 className="text-2xl font-semibold text-gray-800 mb-4">Costo de Inversión</h2>
          <ul className="space-y-2">
            {project.details.investment.map((item, index) => (
              <li key={index} className="flex justify-between items-center text-gray-600">
                <span className="font-medium">{item.name}:</span>
                <span className="font-bold text-gray-800">Bs. {item.value.toLocaleString()}</span>
              </li>
            ))}
          </ul>
        </div>

        {/* Production section */}
        <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200">
          <h2 className="text-2xl font-semibold text-gray-800 mb-4">Costo de Producción</h2>
          <ul className="space-y-2">
            {project.details.production.map((item, index) => (
              <li key={index} className="flex justify-between items-center text-gray-600">
                <span className="font-medium">{item.name}:</span>
                <span className="font-bold text-gray-800">Bs. {item.value.toLocaleString()}</span>
              </li>
            ))}
          </ul>
        </div>
      </div>
      
      {/* VAN & TIR Chart */}
      <div className="bg-white p-6 rounded-2xl shadow-lg border border-gray-200">
        <h2 className="text-2xl font-semibold text-gray-800 mb-4">VAN y TIR (Gráfico de Flujo de Caja)</h2>
        <div className="text-sm text-gray-500 mb-4">
          <p>Valor Actual Neto (VAN): <span className={`font-bold ${project.van > 0 ? 'text-green-600' : 'text-red-600'}`}>Bs. {project.van.toLocaleString()}</span></p>
          <p>Una VAN positiva es deseable. Tu proyecto de Engorde Bovino es rentable, mientras que la Planta de Alimento tiene un VAN negativo, lo que indica un posible riesgo.</p>
        </div>
        
        {/* Simple Line Chart mockup */}
        <ResponsiveContainer width="100%" height={300}>
          <LineChart data={[{ name: 'Año 0', value: 0 }, { name: 'Año 1', value: project.van / 5 * 1 }, { name: 'Año 2', value: project.van / 5 * 2 }, { name: 'Año 3', value: project.van }]}>
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis dataKey="name" />
            <YAxis />
            <Tooltip />
            <Line type="monotone" dataKey="value" stroke={project.van > 0 ? "#22c55e" : "#ef4444"} strokeWidth={3} />
          </LineChart>
        </ResponsiveContainer>
      </div>
    </div>
  );

  // Main rendering logic based on active screen
  let screenComponent;
  switch (activeScreen) {
    case 'cattle':
      screenComponent = <ProjectDetail project={data.dashboard.cattleProject} />;
      break;
    case 'plant':
      screenComponent = <ProjectDetail project={data.dashboard.plantProject} />;
      break;
    case 'dashboard':
    default:
      screenComponent = <Dashboard />;
      break;
  }

  return (
    <div className="min-h-screen bg-gray-100 font-sans antialiased text-gray-900">
      {screenComponent}
    </div>
  );
};

export default App;