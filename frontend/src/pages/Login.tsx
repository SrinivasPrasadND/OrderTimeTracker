import { useState, useEffect } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import { useNavigate } from 'react-router-dom';
import { Eye, EyeOff } from 'lucide-react';
import { login, clearError } from '../store/authSlice';
import type { AppDispatch, RootState } from '../store';
import fmLogo from '../assets/FM_Logo_Primary_pos_rgb - 970.png';
import './Login.css';


export default function Login() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const { loading, error, user } = useSelector((s: RootState) => s.auth);
  const dispatch = useDispatch<AppDispatch>();
  const navigate = useNavigate();

  useEffect(() => {
    if (user) navigate('/work-items');
  }, [user, navigate]);

  useEffect(() => () => { dispatch(clearError()); }, [dispatch]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    dispatch(login({ email, password }));
  };

  return (
    <div className="login-c1">
      {/* Left panel – FM branding */}
      <div className="login-c2">
        {/* Dark overlay */}
        <div className="login-c3" />
      </div>

      {/* Right panel – login form */}
      <div className="login-c7">
        <div className="login-c30">
          <div className="login-c8">
            <div className="login-c23">
              <img src={fmLogo} alt="FM Global" className="login-c10" />
            </div>

            <h3 className="login-c11">
              <span className="login-c31">Welcome to </span>
              <span className="login-c32">Order Operations</span>
            </h3>
            <p className="login-c12">Timesheet & Analytics Portal</p>

            {error && (
              <div className="login-c13">
                {error}
              </div>
            )}

            <form onSubmit={handleSubmit} className="login-c14">
              <div>
                <label className="login-c15">Email</label>
                <input
                  type="email"
                  required
                  value={email}
                  onChange={e => setEmail(e.target.value)}
                  className="login-c16"
                  placeholder="name@fm.com"
                />
              </div>

              <div>
                <label className="login-c15">Password</label>
                <div className="login-c33">
                  <input
                    type={showPassword ? 'text' : 'password'}
                    required
                    value={password}
                    onChange={e => setPassword(e.target.value)}
                    className="login-c16 login-c35"
                    placeholder="*********"
                  />
                  {password && (
                    <button
                      type="button"
                      onClick={() => setShowPassword(v => !v)}
                      className="login-c34"
                      aria-label={showPassword ? 'Hide password' : 'Show password'}
                    >
                      {!showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                    </button>
                  )}
                </div>
              </div>

              <button
                type="submit"
                disabled={loading}
                className="login-c17"
              >
                {loading ? 'Signing in...' : 'Sign In'}
              </button>
            </form>
          </div>

          {/* Quick sign-in */}
          <div className="login-c18">
            <div className="login-c20">
              {[
                { label: 'Agent',   email: 'anjali.sharma@fm.com',  cls: 'login-demo-button--agent'   },
                { label: 'Manager', email: 'deepa.krishnan@fm.com', cls: 'login-demo-button--manager' },
                { label: 'Admin',   email: 'admin@fm.com',          cls: 'login-demo-button--admin'   },
              ].map(c => (
                <button
                  key={c.email}
                  onClick={() => { setEmail(c.email); setPassword('Password@123'); }}
                  className={`login-c21 ${c.cls}`}
                >
                  {c.label}
                </button>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
