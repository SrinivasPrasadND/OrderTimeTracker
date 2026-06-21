import { useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import logo from '../../assets/logo.png';
import { useDispatch, useSelector } from 'react-redux';
import type { RootState, AppDispatch } from '../../store';
import { logout } from '../../store/authSlice';
import './Sidebar.css';
import {
  LayoutDashboard, Clock, FileText, BarChart2, Settings,
  LogOut, ChevronLeft, ChevronRight, Mail, Hash, User, X,
} from 'lucide-react';

interface NavItem {
  to: string;
  label: string;
  icon: React.ReactNode;
  roles: Array<'Agent' | 'Manager' | 'Admin'>;
}

const navItems: NavItem[] = [
  { to: '/work-items',  label: 'Work Items',    icon: <LayoutDashboard size={18} />, roles: ['Agent'] },
  { to: '/time-entry',  label: 'Time Entry',    icon: <Clock size={18} />,           roles: ['Agent'] },
  { to: '/all-orders',  label: 'All Orders',    icon: <FileText size={18} />,        roles: ['Manager', 'Admin'] },
  { to: '/analytics',   label: 'Analytics',     icon: <BarChart2 size={18} />,       roles: ['Manager', 'Admin'] },
  { to: '/admin',       label: 'Admin',         icon: <Settings size={18} />,        roles: ['Admin'] },
];

export default function Sidebar() {
  const { user } = useSelector((s: RootState) => s.auth);
  const dispatch = useDispatch<AppDispatch>();
  const navigate = useNavigate();
  const [collapsed, setCollapsed] = useState(false);
  const [showUserPopup, setShowUserPopup] = useState(false);

  const handleLogout = () => {
    dispatch(logout());
    navigate('/login');
  };

  const visibleItems = navItems.filter(item => user && item.roles.includes(user.role));
  const rolePillClass = user?.role === 'Admin'
    ? 'sidebar-role-pill sidebar-role-pill--admin'
    : user?.role === 'Manager'
      ? 'sidebar-role-pill sidebar-role-pill--manager'
      : 'sidebar-role-pill sidebar-role-pill--agent';
  const modalRoleClass = user?.role === 'Admin'
    ? 'sidebar-modal-role sidebar-modal-role--admin'
    : user?.role === 'Manager'
      ? 'sidebar-modal-role sidebar-modal-role--manager'
      : 'sidebar-modal-role sidebar-modal-role--agent';

  return (
    <>
      <aside className={`sidebar ${collapsed ? 'sidebar--collapsed' : 'sidebar--expanded'}`}>
      {/* Brand */}
      <div className={`sidebar-brand ${collapsed ? 'sidebar-brand--collapsed' : 'sidebar-brand--expanded'}`}>
        <div className="sidebar-c1">
          <img src={logo} alt="Order Ops" className={collapsed ? 'sidebar-logo--collapsed' : 'sidebar-logo--expanded'} />
          {!collapsed && (
            <div className="sidebar-c3">
              <div className="sidebar-c4">Order Ops</div>
              <div className="sidebar-c5">Timesheet Portal</div>
            </div>
          )}
        </div>
        {!collapsed && (
          <button
            onClick={() => setCollapsed(true)}
            className="sidebar-c6"
            title="Collapse sidebar"
          >
            <ChevronLeft size={16} />
          </button>
        )}
      </div>

      {/* Expand toggle — only visible when collapsed */}
      {collapsed && (
        <button
          onClick={() => setCollapsed(false)}
          className="sidebar-c7"
          title="Expand sidebar"
        >
          <ChevronRight size={16} />
        </button>
      )}

      {/* User badge */}
      <div className={`sidebar-user-wrap ${collapsed ? 'sidebar-user-wrap--collapsed' : 'sidebar-user-wrap--expanded'}`}>
        <button
          onClick={() => setShowUserPopup(v => !v)}
          className={`sidebar-user-btn ${collapsed ? 'sidebar-user-btn--collapsed' : 'sidebar-user-btn--expanded'}`}
          title={collapsed ? `${user?.fullName} (${user?.role})` : 'View profile'}
        >
          <div className="sidebar-c8">
            {user?.fullName.charAt(0)}
          </div>
          {!collapsed && (
            <div className="sidebar-c9">
              <div className="sidebar-c10">{user?.fullName}</div>
              <span className={rolePillClass}>
                {user?.role}
              </span>
            </div>
          )}
        </button>
      </div>

      {/* Nav */}
      <nav className="sidebar-nav">
        {visibleItems.map(item => (
          <NavLink
            key={item.to}
            to={item.to}
            title={collapsed ? item.label : ''}
            className={({ isActive }) =>
              `sidebar-nav-link ${collapsed ? 'sidebar-nav-link--collapsed' : ''} ${isActive ? 'sidebar-nav-link--active' : 'sidebar-nav-link--inactive'}`
            }
          >
            <span className="sidebar-c12">{item.icon}</span>
            {!collapsed && (
              <>
                <span className="sidebar-c13">{item.label}</span>
                <ChevronRight size={14} className="sidebar-c14" />
              </>
            )}
          </NavLink>
        ))}
      </nav>

      {/* Logout */}
      <div className="sidebar-footer">
        <button
          onClick={handleLogout}
          title={collapsed ? 'Sign Out' : ''}
          className={`sidebar-signout-btn ${collapsed ? 'sidebar-signout-btn--collapsed' : ''}`}
        >
          <LogOut size={18} className="sidebar-c12" />
          {!collapsed && <span>Sign Out</span>}
        </button>
      </div>
    </aside>

    {/* User profile modal */}
    {showUserPopup && (
      <div
        className="sidebar-c16"
        onClick={() => setShowUserPopup(false)}
      >
        <div
          className="sidebar-c17"
          onClick={e => e.stopPropagation()}
        >
          {/* Modal header */}
          <div className="sidebar-c18">
            <div className="sidebar-c19">
              {user?.fullName.charAt(0)}
            </div>
            <div className="sidebar-c3">
              <div className="sidebar-c20">{user?.fullName}</div>
              <span className={modalRoleClass}>
                {user?.role}
              </span>
            </div>
            <button
              onClick={() => setShowUserPopup(false)}
              className="sidebar-c21"
            >
              <X size={18} />
            </button>
          </div>
          {/* Modal body */}
          <div className="sidebar-c22">
            <div className="sidebar-c23">
              <div className="sidebar-c24">
                <Mail size={15} className="sidebar-c25" />
              </div>
              <div>
                <div className="sidebar-c26">Email</div>
                <div className="sidebar-c27">{user?.email}</div>
              </div>
            </div>
            <div className="sidebar-c23">
              <div className="sidebar-c24">
                <Hash size={15} className="sidebar-c25" />
              </div>
              <div>
                <div className="sidebar-c26">Employee ID</div>
                <div className="sidebar-c27">{user?.employeeID}</div>
              </div>
            </div>
            <div className="sidebar-c23">
              <div className="sidebar-c24">
                <User size={15} className="sidebar-c25" />
              </div>
              <div>
                <div className="sidebar-c26">Role</div>
                <div className="sidebar-c27">{user?.role}</div>
              </div>
            </div>
          </div>
          {/* Modal footer */}
          <div className="sidebar-c28">
            <button
              onClick={() => setShowUserPopup(false)}
              className="sidebar-c29"
            >
              Close
            </button>
            <button
              onClick={() => { setShowUserPopup(false); handleLogout(); }}
              className="sidebar-c30"
            >
              <LogOut size={14} />
              Sign Out
            </button>
          </div>
        </div>
      </div>
    )}
    </>
  );
}
