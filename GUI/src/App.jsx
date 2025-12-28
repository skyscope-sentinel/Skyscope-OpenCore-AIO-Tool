import React, { useState } from 'react';
import { 
  Activity, 
  Cpu, 
  Monitor, 
  Speaker, 
  Zap, 
  Layers, 
  Usb, 
  Code,
  CheckCircle2,
  ChevronRight
} from 'lucide-react';
import { motion } from 'framer-motion';

function App() {
  const [activeTab, setActiveTab] = useState('Dashboard');
  const [isBuilding, setIsBuilding] = useState(false);

  const menuItems = [
    { name: 'System Analysis', icon: <Activity size={20} /> },
    { name: 'ACPI Patches', icon: <Layers size={20} /> },
    { name: 'USB Manager', icon: <Usb size={20} /> },
    { name: 'Audio Injector', icon: <Speaker size={20} /> },
    { name: 'OpenCore Builder', icon: <Code size={20} /> },
  ];

  const hardware = [
    { label: 'CPU', value: 'Intel Core i7-12700K (Alder Lake)', icon: <Cpu />, color: '#3b82f6' },
    { label: 'GPU', value: 'AMD Radeon RX 560D 4GB', icon: <Monitor />, color: '#ef4444' },
    { label: 'Audio', value: 'Realtek Audio Codec Detected', icon: <Speaker />, color: '#10b981' },
  ];

  return (
    <>
      <div className="sidebar">
        <div className="logo">
          <Zap size={24} fill="currentColor" />
          <span>Skyscope AIO</span>
        </div>
        
        <nav>
          {menuItems.map((item) => (
            <div 
              key={item.name}
              className={`nav-item ${activeTab === item.name ? 'active' : ''}`}
              onClick={() => setActiveTab(item.name)}
            >
              {item.icon}
              <span>{item.name}</span>
            </div>
          ))}
        </nav>
      </div>

      <div className="main-content">
        <header className="dashboard-header">
          <motion.h1 
            initial={{ opacity: 0, y: -20 }}
            animate={{ opacity: 1, y: 0 }}
          >
            Hardware Pulse
          </motion.h1>
          <p>Autonomous OpenCore Configuration & Deployment</p>
        </header>

        <section className="card">
          <div className="hardware-pulse">
            {hardware.map((hw, i) => (
              <motion.div 
                key={hw.label}
                className="pulse-row"
                initial={{ opacity: 0, x: -20 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: i * 0.1 }}
              >
                <div className="pulse-icon" style={{ background: hw.color }}>
                  {React.cloneElement(hw.icon, { size: 24, color: 'white' })}
                </div>
                <div className="pulse-info">
                  <label>{hw.label}</label>
                  <h3>{hw.value}</h3>
                </div>
                <div className="pulse-graph">
                  {/* Mock graph line */}
                  <svg width="120" height="40" viewBox="0 0 120 40">
                    <path 
                      d="M0 30 Q 20 10 40 25 T 80 15 T 120 20" 
                      fill="none" 
                      stroke={hw.color} 
                      strokeWidth="2" 
                    />
                  </svg>
                </div>
                <ChevronRight size={20} color="#94a3b8" />
              </motion.div>
            ))}
          </div>
        </section>

        <div className="build-button-container">
          <motion.button 
            className="build-button"
            whileHover={{ scale: 1.1 }}
            whileTap={{ scale: 0.95 }}
            onClick={() => setIsBuilding(true)}
          >
            {isBuilding ? 'Constructing...' : 'Automated Build'}
          </motion.button>
        </div>

        {isBuilding && (
          <motion.div 
            className="card"
            style={{ marginTop: '24px', textAlign: 'center' }}
            initial={{ opacity: 0, scale: 0.9 }}
            animate={{ opacity: 1, scale: 1 }}
          >
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '12px', color: '#10b981' }}>
              <CheckCircle2 size={24} />
              <span style={{ fontWeight: 600 }}>Provisioning EFI for B760/Alder Lake...</span>
            </div>
          </motion.div>
        )}
      </div>
    </>
  );
}

export default App;
