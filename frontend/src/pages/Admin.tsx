import { useState, useEffect, useCallback } from 'react';
import { adminApi, fieldEngineersApi, holdReasonsApi } from '../services/api';
import type { AppUser, Activity, SubActivity, FieldEngineer, HoldReason } from '../types';
import { Plus, Pencil, Trash2, X, Users, BookOpen, ToggleLeft, ToggleRight, HardHat, PauseCircle, ChevronLeft, ChevronRight } from 'lucide-react';
import './Admin.css';

type Tab = 'users' | 'activities' | 'fieldEngineers' | 'holdReasons';
type ActivitySubTab = 'activities' | 'subActivities';

const ROLES = ['Agent', 'Manager', 'Admin'];

export default function Admin() {
  const [tab, setTab] = useState<Tab>('users');
  const [users, setUsers] = useState<AppUser[]>([]);
  const [activities, setActivities] = useState<Activity[]>([]);
  const [activitySubTab, setActivitySubTab] = useState<ActivitySubTab>('activities');

  // SubActivity state
  const [subActivities, setSubActivities] = useState<SubActivity[]>([]);
  const [showSAForm, setShowSAForm] = useState(false);
  const [editSA, setEditSA] = useState<SubActivity | null>(null);
  const [saForm, setSAForm] = useState({ name: '', description: '', displayOrder: 0 });

  // Field Engineer state
  const [fieldEngineers, setFieldEngineers] = useState<FieldEngineer[]>([]);
  const [lssUsers, setLssUsers] = useState<AppUser[]>([]);
  const [showFEForm, setShowFEForm] = useState(false);
  const [editFE, setEditFE] = useState<FieldEngineer | null>(null);
  const [feForm, setFEForm] = useState({ name: '', email: '', phone: '', region: '', agentName: '', notes: '' });

  // Hold Reason state
  const [holdReasons, setHoldReasons] = useState<HoldReason[]>([]);
  const [showHRForm, setShowHRForm] = useState(false);
  const [editHR, setEditHR] = useState<HoldReason | null>(null);
  const [hrForm, setHRForm] = useState({ name: '', description: '' });
  // Pagination
  const PAGE_SIZE = 10;
  const [usersPage, setUsersPage] = useState(1);
  const [actPage, setActPage] = useState(1);
  const [saPage, setSaPage] = useState(1);
  const [fePage, setFePage] = useState(1);
  const [hrPage, setHrPage] = useState(1);

  // User form
  const [showUserForm, setShowUserForm] = useState(false);
  const [editUser, setEditUser] = useState<AppUser | null>(null);
  const [userForm, setUserForm] = useState({ fullName: '', email: '', employeeID: '', password: '', role: 'Agent', department: '' });

  // Activity form
  const [showActForm, setShowActForm] = useState(false);
  const [editActivity, setEditActivity] = useState<Activity | null>(null);
  const [actForm, setActForm] = useState({ name: '', description: '', displayOrder: 0 });

  const loadUsers = useCallback(async () => {
    const { data } = await adminApi.getUsers();
    setUsers(data);
  }, []);

  const loadActivities = useCallback(async () => {
    const { data } = await adminApi.getActivities();
    setActivities(data);
  }, []);

  const loadSubActivities = useCallback(async () => {
    const { data } = await adminApi.getSubActivities();
    setSubActivities(data);
  }, []);

  const loadFieldEngineers = useCallback(async () => {
    const { data } = await fieldEngineersApi.getAll();
    setFieldEngineers(data);
  }, []);

  const loadLssUsers = useCallback(async () => {
    const { data } = await adminApi.getUsersForLss();
    setLssUsers(
      data.filter(u => {
        const role = String((u as any).role ?? (u as any).Role ?? '').toLowerCase();
        return u.isActive && role === 'agent';
      })
    );
  }, []);

  const loadHoldReasons = useCallback(async () => {
    const { data } = await holdReasonsApi.getAll(true);
    setHoldReasons(data);
  }, []);

  useEffect(() => {
    if (tab === 'users') loadUsers();
    else if (tab === 'activities') { loadActivities(); loadSubActivities(); }
    else if (tab === 'fieldEngineers') {
      loadFieldEngineers();
      loadLssUsers();
    }
    else loadHoldReasons();
  }, [tab, loadUsers, loadActivities, loadSubActivities, loadFieldEngineers, loadLssUsers, loadHoldReasons]);

  const handleSaveUser = async () => {
    if (editUser) {
      await adminApi.updateUser(editUser.userID, { fullName: userForm.fullName, email: userForm.email, role: userForm.role as any, department: userForm.department, isActive: editUser.isActive });
    } else {
      await adminApi.createUser({ fullName: userForm.fullName, email: userForm.email, employeeID: userForm.employeeID, password: userForm.password, role: userForm.role as any, department: userForm.department });
    }
    setShowUserForm(false); loadUsers();
  };

  const handleDeleteUser = async (id: number) => {
    if (!confirm('Deactivate this user?')) return;
    await adminApi.deleteUser(id);
    loadUsers();
  };

  const handleSaveActivity = async () => {
    if (editActivity) {
      await adminApi.updateActivity(editActivity.activityID, actForm);
    } else {
      await adminApi.createActivity(actForm);
    }
    setShowActForm(false); loadActivities();
  };

  const handleToggleActivity = async (id: number, current: boolean) => {
    await adminApi.toggleActivity(id, !current);
    loadActivities();
  };

  const handleSaveSA = async () => {
    if (editSA) {
      await adminApi.updateSubActivity(editSA.subActivityID, saForm);
    } else {
      await adminApi.createSubActivity(saForm);
    }
    setShowSAForm(false);
    loadSubActivities();
  };

  const handleToggleSA = async (id: number, current: boolean) => {
    await adminApi.toggleSubActivity(id, !current);
    loadSubActivities();
  };

  const handleDeleteSA = async (id: number) => {
    if (!confirm('Delete this sub-activity?')) return;
    await adminApi.deleteSubActivity(id);
    loadSubActivities();
  };

  const handleSaveFE = async () => {
    if (editFE) {
      await fieldEngineersApi.update(editFE.fieldEngineerID, { ...feForm, isActive: editFE.isActive });
    } else {
      await fieldEngineersApi.create(feForm);
    }
    setShowFEForm(false);
    loadFieldEngineers();
  };

  const handleDeleteFE = async (id: number) => {
    if (!confirm('Delete this field engineer?')) return;
    await fieldEngineersApi.delete(id);
    loadFieldEngineers();
  };

  const handleToggleFE = async (id: number, current: boolean) => {
    await fieldEngineersApi.toggle(id, !current);
    loadFieldEngineers();
  };

  const handleSaveHR = async () => {
    if (editHR) {
      await holdReasonsApi.update(editHR.holdReasonID, hrForm);
    } else {
      await holdReasonsApi.create(hrForm);
    }
    setShowHRForm(false);
    loadHoldReasons();
  };

  const handleToggleHR = async (id: number, current: boolean) => {
    await holdReasonsApi.toggle(id, !current);
    loadHoldReasons();
  };

  const handleDeleteHR = async (id: number) => {
    if (!confirm('Delete this hold reason? This cannot be undone.')) return;
    await holdReasonsApi.delete(id);
    loadHoldReasons();
  };

  const roleColor: Record<string, string> = {
    Admin: 'admin-role admin-role--admin',
    Manager: 'admin-role admin-role--manager',
    Agent: 'admin-role admin-role--agent',
  };

  const tabButtonClass = (isActive: boolean) =>
    `admin-tab-btn ${isActive ? 'admin-tab-btn--active' : 'admin-tab-btn--inactive'}`;

  const activeBadgeClass = (isActive: boolean) =>
    isActive ? 'admin-status admin-status--active' : 'admin-status admin-status--inactive';

  const toggleClass = (isActive: boolean) =>
    `admin-toggle ${isActive ? 'admin-toggle--active' : 'admin-toggle--inactive'}`;

  return (
    <div className="admin-c1">
      <div className="admin-c2">
        <h1 className="admin-c3">Administration</h1>
        <p className="admin-c4">Manage users and activity taxonomy</p>
      </div>

      {/* Tabs */}
      <div className="admin-c5">
        {([['users', 'Users', <Users size={14} />], ['activities', 'Activity Taxonomy', <BookOpen size={14} />], ['fieldEngineers', 'Field Engineers', <HardHat size={14} />], ['holdReasons', 'Hold Reasons', <PauseCircle size={14} />]] as [Tab, string, React.ReactNode][]).map(([key, label, icon]) => (
          <button key={key} onClick={() => setTab(key)} className={tabButtonClass(tab === key)}>
            {icon} {label}
          </button>
        ))}
      </div>

      {/* Users Tab */}
      {tab === 'users' && (
        <div>
          <div className="admin-c6">
            <button onClick={() => { setEditUser(null); setUserForm({ fullName: '', email: '', employeeID: '', password: '', role: 'Agent', department: '' }); setShowUserForm(true); }}
              className="admin-c7">
              <Plus size={15} /> Add User
            </button>
          </div>
          <div className="admin-c8">
            <table className="admin-c9">
              <thead>
                <tr className="admin-c10">
                  {['Employee ID', 'Name', 'Email', 'Role', 'Department', 'Status', 'Actions'].map(h => (
                    <th key={h} className="admin-c11">{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {users.slice((usersPage - 1) * PAGE_SIZE, usersPage * PAGE_SIZE).map(u => (
                  <tr key={u.userID} className="admin-c12">
                    <td className="admin-c13">{u.employeeID}</td>
                    <td className="admin-c14">{u.fullName}</td>
                    <td className="admin-c15">{u.email}</td>
                    <td className="admin-c16"><span className={roleColor[u.role]}>{u.role}</span></td>
                    <td className="admin-c15">{u.department || '—'}</td>
                    <td className="admin-c16">
                      <span className={activeBadgeClass(u.isActive)}>{u.isActive ? 'Active' : 'Inactive'}</span>
                    </td>
                    {/* <td className="admin-c17">{u.lastLoginAt ? format(new Date(u.lastLoginAt), 'dd MMM HH:mm') : 'Never'}</td> */}
                    <td className="admin-c16">
                      <div className="admin-c18">
                        <button onClick={() => { setEditUser(u); setUserForm({ fullName: u.fullName, email: u.email, employeeID: u.employeeID, password: '', role: u.role, department: u.department || '' }); setShowUserForm(true); }}
                          className="admin-c19"><Pencil size={13} /></button>
                        {u.role !== 'Admin' && (
                          <button onClick={() => handleDeleteUser(u.userID)}
                            className="admin-c20"><Trash2 size={13} /></button>
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
            {Math.ceil(users.length / PAGE_SIZE) > 1 && (
              <div className="admin-pagination">
                <span className="admin-pagination-info">{users.length} users</span>
                <div className="admin-pagination-controls">
                  <button disabled={usersPage === 1} onClick={() => setUsersPage(p => p - 1)} className="admin-pagination-btn"><ChevronLeft size={14} /></button>
                  <span className="admin-pagination-label">Page {usersPage} of {Math.ceil(users.length / PAGE_SIZE)}</span>
                  <button disabled={usersPage >= Math.ceil(users.length / PAGE_SIZE)} onClick={() => setUsersPage(p => p + 1)} className="admin-pagination-btn"><ChevronRight size={14} /></button>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Activities Tab */}
      {tab === 'activities' && (
        <div className="admin-act-split">
          {/* Left: vertical sub-tab nav */}
          <div className="admin-act-sidenav">
            <button
              className={`admin-tab-btn ${activitySubTab === 'activities' ? 'admin-tab-btn--active' : 'admin-tab-btn--inactive'}`}
              onClick={() => { setActivitySubTab('activities'); setActPage(1); }}
            >
              <BookOpen size={14} /> Activities
            </button>
            <button
              className={`admin-tab-btn ${activitySubTab === 'subActivities' ? 'admin-tab-btn--active' : 'admin-tab-btn--inactive'}`}
              onClick={() => { setActivitySubTab('subActivities'); setSaPage(1); }}
            >
              <BookOpen size={14} /> Sub Activities
            </button>
          </div>

          {/* Right: content */}
          <div className="admin-act-content">
            {/* ── Activities sub-tab ────────────────────────────────────── */}
            {activitySubTab === 'activities' && (
              <div>
                <div className="admin-c6">
                  <button onClick={() => { setEditActivity(null); setActForm({ name: '', description: '', displayOrder: 0 }); setShowActForm(true); }}
                    className="admin-c7">
                    <Plus size={15} /> Add Activity
                  </button>
                </div>
                <div className="admin-c8">
                  <table className="admin-c9">
                    <thead>
                      <tr className="admin-c10">
                        {['#', 'Name', 'Description', 'Status', 'Actions'].map(h => (
                          <th key={h} className="admin-c11">{h}</th>
                        ))}
                      </tr>
                    </thead>
                    <tbody>
                      {activities.length === 0 ? (
                        <tr><td colSpan={5} className="admin-c29">No activities yet.</td></tr>
                      ) : activities.slice((actPage - 1) * PAGE_SIZE, actPage * PAGE_SIZE).map((a, idx) => (
                        <tr key={a.activityID} className={`admin-c12 ${!a.isActive ? 'admin-row--inactive' : ''}`}>
                          <td className="admin-c45">{(actPage - 1) * PAGE_SIZE + idx + 1}</td>
                          <td className="admin-c14">{a.name}</td>
                          <td className="admin-c46">{a.description || '—'}</td>
                          <td className="admin-c16">
                            <button onClick={() => handleToggleActivity(a.activityID, a.isActive)} className={toggleClass(a.isActive)}>
                              {a.isActive ? <><ToggleRight size={14} /> Active</> : <><ToggleLeft size={14} /> Inactive</>}
                            </button>
                          </td>
                          <td className="admin-c16">
                            <div className="admin-c18">
                              <button onClick={() => { setEditActivity(a); setActForm({ name: a.name, description: a.description || '', displayOrder: a.displayOrder }); setShowActForm(true); }}
                                className="admin-c19"><Pencil size={13} /></button>
                            </div>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                  {Math.ceil(activities.length / PAGE_SIZE) > 1 && (
                    <div className="admin-pagination">
                      <span className="admin-pagination-info">{activities.length} activities</span>
                      <div className="admin-pagination-controls">
                        <button disabled={actPage === 1} onClick={() => setActPage(p => p - 1)} className="admin-pagination-btn"><ChevronLeft size={14} /></button>
                        <span className="admin-pagination-label">Page {actPage} of {Math.ceil(activities.length / PAGE_SIZE)}</span>
                        <button disabled={actPage >= Math.ceil(activities.length / PAGE_SIZE)} onClick={() => setActPage(p => p + 1)} className="admin-pagination-btn"><ChevronRight size={14} /></button>
                      </div>
                    </div>
                  )}
                </div>
              </div>
            )}

            {/* ── Sub Activities sub-tab ─────────────────────────────────── */}
            {activitySubTab === 'subActivities' && (
              <div>
                <div className="admin-c6">
                  <button onClick={() => { setEditSA(null); setSAForm({ name: '', description: '', displayOrder: 0 }); setShowSAForm(true); }}
                    className="admin-c7">
                    <Plus size={15} /> Add Sub Activity
                  </button>
                </div>
                <div className="admin-c8">
                  <table className="admin-c9">
                    <thead>
                      <tr className="admin-c10">
                        {['#', 'Name', 'Description', 'Status', 'Actions'].map(h => (
                          <th key={h} className="admin-c11">{h}</th>
                        ))}
                      </tr>
                    </thead>
                    <tbody>
                      {subActivities.length === 0 ? (
                        <tr><td colSpan={5} className="admin-c29">No sub-activities yet.</td></tr>
                      ) : subActivities.slice((saPage - 1) * PAGE_SIZE, saPage * PAGE_SIZE).map((s, idx) => (
                        <tr key={s.subActivityID} className={`admin-c12 ${!s.isActive ? 'admin-row--inactive' : ''}`}>
                          <td className="admin-c45">{(saPage - 1) * PAGE_SIZE + idx + 1}</td>
                          <td className="admin-c14">{s.name}</td>
                          <td className="admin-c46">{s.description || '—'}</td>
                          <td className="admin-c16">
                            <button onClick={() => handleToggleSA(s.subActivityID, s.isActive)} className={toggleClass(s.isActive)}>
                              {s.isActive ? <><ToggleRight size={14} /> Active</> : <><ToggleLeft size={14} /> Inactive</>}
                            </button>
                          </td>
                          <td className="admin-c16">
                            <div className="admin-c18">
                              <button onClick={() => { setEditSA(s); setSAForm({ name: s.name, description: s.description || '', displayOrder: s.displayOrder }); setShowSAForm(true); }}
                                className="admin-c19"><Pencil size={13} /></button>
                              <button onClick={() => handleDeleteSA(s.subActivityID)}
                                className="admin-c20"><Trash2 size={13} /></button>
                            </div>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                  {Math.ceil(subActivities.length / PAGE_SIZE) > 1 && (
                    <div className="admin-pagination">
                      <span className="admin-pagination-info">{subActivities.length} sub-activities</span>
                      <div className="admin-pagination-controls">
                        <button disabled={saPage === 1} onClick={() => setSaPage(p => p - 1)} className="admin-pagination-btn"><ChevronLeft size={14} /></button>
                        <span className="admin-pagination-label">Page {saPage} of {Math.ceil(subActivities.length / PAGE_SIZE)}</span>
                        <button disabled={saPage >= Math.ceil(subActivities.length / PAGE_SIZE)} onClick={() => setSaPage(p => p + 1)} className="admin-pagination-btn"><ChevronRight size={14} /></button>
                      </div>
                    </div>
                  )}
                </div>
              </div>
            )}
          </div>
        </div>
      )}


      {/* Field Engineers Tab */}
      {tab === 'fieldEngineers' && (
        <div>
          <div className="admin-c6">
            <button onClick={() => { setEditFE(null); setFEForm({ name: '', email: '', phone: '', region: '', agentName: '', notes: '' }); setShowFEForm(true); }}
              className="admin-c7">
              <Plus size={15} /> Add Field Engineer
            </button>
          </div>
          <div className="admin-c8">
            <table className="admin-c9">
              <thead>
                <tr className="admin-c10">
                  {['Name', 'Email', 'Phone', 'Region', 'Agent', 'Status', 'Actions'].map(h => (
                    <th key={h} className="admin-c11">{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {fieldEngineers.length === 0 ? (
                  <tr><td colSpan={7} className="admin-c29">No field engineers yet.</td></tr>
                ) : fieldEngineers.slice((fePage - 1) * PAGE_SIZE, fePage * PAGE_SIZE).map(fe => (
                  <tr key={fe.fieldEngineerID} className="admin-c12">
                    <td className="admin-c14">{fe.name}</td>
                    <td className="admin-c15">{fe.email || '—'}</td>
                    <td className="admin-c15">{fe.phone || '—'}</td>
                    <td className="admin-c15">{fe.region || '—'}</td>
                    <td className="admin-c15">{fe.agentName || '—'}</td>
                    <td className="admin-c16">
                      <button onClick={() => handleToggleFE(fe.fieldEngineerID, fe.isActive)} className={toggleClass(fe.isActive)}>
                        {fe.isActive ? <><ToggleRight size={14} /> Active</> : <><ToggleLeft size={14} /> Inactive</>}
                      </button>
                    </td>
                    <td className="admin-c16">
                      <div className="admin-c18">
                        <button onClick={() => { setEditFE(fe); setFEForm({ name: fe.name, email: fe.email || '', phone: fe.phone || '', region: fe.region || '', agentName: fe.agentName || '', notes: fe.notes || '' }); setShowFEForm(true); }}
                          className="admin-c19"><Pencil size={13} /></button>
                        <button onClick={() => handleDeleteFE(fe.fieldEngineerID)}
                          className="admin-c20"><Trash2 size={13} /></button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
            {Math.ceil(fieldEngineers.length / PAGE_SIZE) > 1 && (
              <div className="admin-pagination">
                <span className="admin-pagination-info">{fieldEngineers.length} field engineers</span>
                <div className="admin-pagination-controls">
                  <button disabled={fePage === 1} onClick={() => setFePage(p => p - 1)} className="admin-pagination-btn"><ChevronLeft size={14} /></button>
                  <span className="admin-pagination-label">Page {fePage} of {Math.ceil(fieldEngineers.length / PAGE_SIZE)}</span>
                  <button disabled={fePage >= Math.ceil(fieldEngineers.length / PAGE_SIZE)} onClick={() => setFePage(p => p + 1)} className="admin-pagination-btn"><ChevronRight size={14} /></button>
                </div>
              </div>
            )}
          </div>
        </div>
      )}


      {/* User Form Modal */}
      {showUserForm && (
        <div className="admin-c30">
          <div className="admin-c31">
            <div className="admin-c32">
              <h2 className="admin-c24">{editUser ? 'Edit User' : 'Add User'}</h2>
              <button onClick={() => setShowUserForm(false)}><X size={20} className="admin-c33" /></button>
            </div>
            <div className="admin-c34">
              <div><label className="admin-c35">Full Name <span className="req">*</span></label><input value={userForm.fullName} onChange={e => setUserForm(f => ({ ...f, fullName: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Email <span className="req">*</span></label><input type="email" value={userForm.email} onChange={e => setUserForm(f => ({ ...f, email: e.target.value }))} className="admin-c36" /></div>
              {!editUser && <div><label className="admin-c35">Employee ID <span className="req">*</span></label><input value={userForm.employeeID} onChange={e => setUserForm(f => ({ ...f, employeeID: e.target.value }))} className="admin-c36" /></div>}
              {!editUser && <div><label className="admin-c35">Password <span className="req">*</span></label><input type="password" value={userForm.password} onChange={e => setUserForm(f => ({ ...f, password: e.target.value }))} className="admin-c36" /></div>}
              <div><label className="admin-c35">Role</label>
                <select value={userForm.role} onChange={e => setUserForm(f => ({ ...f, role: e.target.value }))} className="admin-c36">
                  {ROLES.map(r => <option key={r}>{r}</option>)}
                </select>
              </div>
              <div><label className="admin-c35">Department</label><input value={userForm.department} onChange={e => setUserForm(f => ({ ...f, department: e.target.value }))} className="admin-c36" /></div>
            </div>
            <div className="admin-c37">
              <button onClick={() => setShowUserForm(false)} className="admin-c38">Cancel</button>
              <button onClick={handleSaveUser} className="admin-c39">{editUser ? 'Update' : 'Create'}</button>
            </div>
          </div>
        </div>
      )}

      {/* Activity Form Modal */}
      {showActForm && (
        <div className="admin-c30">
          <div className="admin-c40">
            <div className="admin-c41">
              <h2 className="admin-c24">{editActivity ? 'Edit Activity' : 'Activity'}</h2>
              <button onClick={() => setShowActForm(false)}><X size={20} className="admin-c33" /></button>
            </div>
            <div className="admin-c21">
              <div><label className="admin-c35">Name <span className="req">*</span></label><input value={actForm.name} onChange={e => setActForm(f => ({ ...f, name: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Description</label><input value={actForm.description} onChange={e => setActForm(f => ({ ...f, description: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Display Order</label><input type="number" value={actForm.displayOrder} onChange={e => setActForm(f => ({ ...f, displayOrder: +e.target.value }))} className="admin-c36" /></div>
            </div>
            <div className="admin-c42">
              <button onClick={() => setShowActForm(false)} className="admin-c38">Cancel</button>
              <button onClick={handleSaveActivity} className="admin-c39">{editActivity ? 'Update' : 'Save'}</button>
            </div>
          </div>
        </div>
      )}

      {/* Sub Activity Form Modal */}
      {showSAForm && (
        <div className="admin-c30">
          <div className="admin-c40">
            <div className="admin-c41">
              <h2 className="admin-c24">{editSA ? 'Edit Sub Activity' : 'New Sub Activity'}</h2>
              <button onClick={() => setShowSAForm(false)}><X size={20} className="admin-c33" /></button>
            </div>
            <div className="admin-c21">
              <div><label className="admin-c35">Name <span className="req">*</span></label><input value={saForm.name} onChange={e => setSAForm(f => ({ ...f, name: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Description</label><input value={saForm.description} onChange={e => setSAForm(f => ({ ...f, description: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Display Order</label><input type="number" value={saForm.displayOrder} onChange={e => setSAForm(f => ({ ...f, displayOrder: +e.target.value }))} className="admin-c36" /></div>
            </div>
            <div className="admin-c42">
              <button onClick={() => setShowSAForm(false)} className="admin-c38">Cancel</button>
              <button onClick={handleSaveSA} className="admin-c39">{editSA ? 'Update' : 'Create'}</button>
            </div>
          </div>
        </div>
      )}

      {/* Hold Reasons Tab */}
      {tab === 'holdReasons' && (
        <div>
          <div className="admin-c6">
            <button onClick={() => { setEditHR(null); setHRForm({ name: '', description: '' }); setShowHRForm(true); }}
              className="admin-c7">
              <Plus size={15} /> Add Reason
            </button>
          </div>
          <div className="admin-c8">
            <table className="admin-c9">
              <thead>
                <tr className="admin-c10">
                  {['#', 'Name', 'Description', 'Status', 'Actions'].map(h => (
                    <th key={h} className="admin-c11">{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {(() => {
                  const filtered = holdReasons;
                  const paged = filtered.slice((hrPage - 1) * PAGE_SIZE, hrPage * PAGE_SIZE);
                  return filtered.length === 0 ? (
                    <tr><td colSpan={5} className="admin-c29">No hold reasons found.</td></tr>
                  ) : paged.map((r, idx) => (
                    <tr key={r.holdReasonID} className={`admin-c12 ${!r.isActive ? 'admin-row--inactive' : ''}`}>
                      <td className="admin-c45">{(hrPage - 1) * PAGE_SIZE + idx + 1}</td>
                      <td className="admin-c14">{r.name}</td>
                      <td className="admin-c46">{r.description || '—'}</td>
                      <td className="admin-c16">
                        <button onClick={() => handleToggleHR(r.holdReasonID, r.isActive)} className={toggleClass(r.isActive)}>
                          {r.isActive ? <><ToggleRight size={14} /> Active</> : <><ToggleLeft size={14} /> Inactive</>}
                        </button>
                      </td>
                      <td className="admin-c16">
                        <div className="admin-c18">
                          <button onClick={() => { setEditHR(r); setHRForm({ name: r.name, description: r.description || '' }); setShowHRForm(true); }}
                            className="admin-c19"><Pencil size={13} /></button>
                          <button onClick={() => handleDeleteHR(r.holdReasonID)}
                            className="admin-c20"><Trash2 size={13} /></button>
                        </div>
                      </td>
                    </tr>
                  ));
                })()}
              </tbody>
            </table>
            {(() => {
              const filtered = holdReasons;
              const totalPages = Math.ceil(filtered.length / PAGE_SIZE);
              return totalPages > 1 ? (
                <div className="admin-pagination">
                  <span className="admin-pagination-info">{filtered.length} reasons</span>
                  <div className="admin-pagination-controls">
                    <button disabled={hrPage === 1} onClick={() => setHrPage(p => p - 1)} className="admin-pagination-btn"><ChevronLeft size={14} /></button>
                    <span className="admin-pagination-label">Page {hrPage} of {totalPages}</span>
                    <button disabled={hrPage >= totalPages} onClick={() => setHrPage(p => p + 1)} className="admin-pagination-btn"><ChevronRight size={14} /></button>
                  </div>
                </div>
              ) : null;
            })()}
          </div>
        </div>
      )}


      {/* Field Engineer Form Modal */}
      {showFEForm && (
        <div className="admin-c30">
          <div className="admin-c31">
            <div className="admin-c32">
              <h2 className="admin-c24">{editFE ? 'Edit Field Engineer' : 'Add Field Engineer'}</h2>
              <button onClick={() => setShowFEForm(false)}><X size={20} className="admin-c33" /></button>
            </div>
            <div className="admin-c34">
              <div><label className="admin-c35">Name <span className="req">*</span></label><input value={feForm.name} onChange={e => setFEForm(f => ({ ...f, name: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Email</label><input type="email" value={feForm.email} onChange={e => setFEForm(f => ({ ...f, email: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Phone</label><input value={feForm.phone} onChange={e => setFEForm(f => ({ ...f, phone: e.target.value }))} className="admin-c36" /></div>
              <div><label className="admin-c35">Region</label>
                <select value={feForm.region} onChange={e => setFEForm(f => ({ ...f, region: e.target.value }))} className="admin-c36">
                  <option value="">Select Region</option>
                  <option>EMEA</option>
                  <option>APAC</option>
                </select>
              </div>
              <div>
                <label className="admin-c35">Agent</label>
                <select value={feForm.agentName} onChange={e => setFEForm(f => ({ ...f, agentName: e.target.value }))} className="admin-c36">
                  <option value="">Select Agent</option>
                  {lssUsers.map(u => {
                    const fullName = (u as any).fullName ?? (u as any).FullName ?? '';
                    return (
                      <option key={u.userID} value={fullName}>{fullName}</option>
                    );
                  })}
                </select>
              </div>
              <div><label className="admin-c35">Notes</label><textarea value={feForm.notes} onChange={e => setFEForm(f => ({ ...f, notes: e.target.value }))} rows={3} className="admin-c47" /></div>
            </div>
            <div className="admin-c37">
              <button onClick={() => setShowFEForm(false)} className="admin-c38">Cancel</button>
              <button onClick={handleSaveFE} className="admin-c39">{editFE ? 'Update' : 'Create'}</button>
            </div>
          </div>
        </div>
      )}

      {/* Hold Reason Form Modal */}
      {showHRForm && (
        <div className="admin-c30">
          <div className="admin-c31">
            <div className="admin-c32">
              <h2 className="admin-c24">{editHR ? 'Edit Hold Reason' : 'Add Hold Reason'}</h2>
              <button onClick={() => setShowHRForm(false)}><X size={20} className="admin-c33" /></button>
            </div>
            <div className="admin-c34">
              <div>
                <label className="admin-c35">Name <span className="req">*</span></label>
                <input value={hrForm.name} onChange={e => setHRForm(f => ({ ...f, name: e.target.value }))} className="admin-c36" placeholder="e.g. Site Access Restricted" />
              </div>
              <div>
                <label className="admin-c35">Description</label>
                <textarea rows={4} value={hrForm.description} onChange={e => setHRForm(f => ({ ...f, description: e.target.value }))} className="admin-c47" placeholder="Explain when this reason applies…" />
              </div>
            </div>
            <div className="admin-c37">
              <button onClick={() => setShowHRForm(false)} className="admin-c38">Cancel</button>
              <button onClick={handleSaveHR} className="admin-c39">{editHR ? 'Update' : 'Create'}</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
