import Sidebar from './Sidebar';
import { Outlet } from 'react-router-dom';
import { Toaster } from 'sonner';
import './Layout.css';

export default function Layout() {
  return (
    <div className="layout-c1">
      <Sidebar />
      <main className="layout-c2">
        <Outlet />
      </main>
      <Toaster position="top-center" richColors />
    </div>
  );
}
