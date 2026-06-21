import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { Provider, useSelector } from 'react-redux';
import type { RootState } from './store';
import { store } from './store';
import Layout from './components/Layout/Layout';
import ProtectedRoute from './components/common/ProtectedRoute';
import Login from './pages/Login';
import WorkItems from './pages/WorkItems';
import TimeEntry from './pages/TimeEntry';
import AllOrders from './pages/AllOrders';
import Analytics from './pages/Analytics';
import Admin from './pages/Admin';
import './App.css';

function HomeRedirect() {
  const { user } = useSelector((s: RootState) => s.auth);
  if (!user) return <Navigate to="/login" replace />;
  if (user.role === 'Manager' || user.role === 'Admin') return <Navigate to="/all-orders" replace />;
  return <Navigate to="/work-items" replace />;
}

export default function App() {
  return (
    <Provider store={store}>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route path="/unauthorized" element={
            <div className="app-c1">
              <div className="app-c2">
                <div className="app-c3">??</div>
                <h1 className="app-c4">Access Denied</h1>
                <p className="app-c5">You don't have permission to access this page.</p>
                <a href="/work-items" className="app-c6">Go to home</a>
              </div>
            </div>
          } />
          <Route element={<ProtectedRoute />}>
            <Route element={<Layout />}>
              <Route element={<ProtectedRoute allowedRoles={['Agent']} />}>
                <Route path="/work-items" element={<WorkItems />} />
              </Route>
              <Route element={<ProtectedRoute allowedRoles={['Agent']} />}>
                <Route path="/time-entry" element={<TimeEntry />} />
              </Route>
              <Route element={<ProtectedRoute allowedRoles={['Manager', 'Admin']} />}>
                <Route path="/all-orders" element={<AllOrders />} />
                <Route path="/analytics" element={<Analytics />} />
              </Route>
              <Route element={<ProtectedRoute allowedRoles={['Admin']} />}>
                <Route path="/admin" element={<Admin />} />
              </Route>
              <Route path="/" element={<HomeRedirect />} />
            </Route>
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </Provider>
  );
}
