import { Navigate, Outlet } from 'react-router-dom';
import { useSelector } from 'react-redux';
import type { RootState } from '../../store';

interface Props {
  allowedRoles?: Array<'Agent' | 'Manager' | 'Admin'>;
}

export default function ProtectedRoute({ allowedRoles }: Props) {
  const { user } = useSelector((s: RootState) => s.auth);

  if (!user) return <Navigate to="/login" replace />;
  if (allowedRoles && !allowedRoles.includes(user.role)) {
    const home = user.role === 'Agent' ? '/work-items' : '/all-orders';
    return <Navigate to={home} replace />;
  }
  return <Outlet />;
}
