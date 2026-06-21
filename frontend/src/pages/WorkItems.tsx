import { useState, useEffect, useCallback } from 'react';
import { ordersApi, fieldEngineersApi, holdReasonsApi } from '../services/api';
import type { Order, CreateOrderRequest, PagedResult, OrderObjective, FieldEngineer, HoldReason, OrderVisitType } from '../types';
import { OrderPriority, PRIORITY_LABEL, VISIT_TYPE_LABEL, VISIT_TYPE_OPTIONS } from '../types';
import { Plus, Pencil, Trash2, Eye, Search, X, ChevronLeft, ChevronRight, MoreVertical } from 'lucide-react';
import { format } from 'date-fns';
import { toast } from 'sonner';
import DateTimePicker from '../components/common/DateTimePicker';
import './WorkItems.css';

const REGIONS = ['EMEA', 'APAC'];
const STATUSES = [
  'Active', 'In Progress', 'Confirmed', 'Tentative', 'Completed', 'On Hold', 'Cancelled',
  'Confirmed Site Visit', 'Confirmed Site Visit – Agenda to be sent',
  'Office based', 'Out of Office', 'Preplanning Site Visit',
  'Report Writing', 'Schedule Local Visits', 'Tentative Site Visit',
  'Training', 'Travel',
];
const OBJECTIVES = [0, 1, 2, 3, 4, 5] as const;

const emptyForm: CreateOrderRequest = {
  clientName: '', location: '', region: '',
  dueDate: '', scheduledDate: '', status: 'Active', priority: OrderPriority.Medium,
  notes: '',
};

const statusColor: Record<string, string> = {
  'Active':      'workitems-status workitems-status--active',
  'In Progress': 'workitems-status workitems-status--inprogress',
  'Confirmed':   'workitems-status workitems-status--confirmed',
  'Tentative':   'workitems-status workitems-status--tentative',
  'Completed':   'workitems-status workitems-status--completed',
  'On Hold':     'workitems-status workitems-status--onhold',
  'Cancelled':   'workitems-status workitems-status--cancelled',
  'Confirmed Site Visit':                       'workitems-status workitems-status--confirmed-site-visit',
  'Confirmed Site Visit – Agenda to be sent':   'workitems-status workitems-status--confirmed-agenda',
  'Office based':                               'workitems-status workitems-status--office-based',
  'Out of Office':                              'workitems-status workitems-status--out-of-office',
  'Preplanning Site Visit':                     'workitems-status workitems-status--preplanning',
  'Report Writing':                             'workitems-status workitems-status--report-writing',
  'Schedule Local Visits':                      'workitems-status workitems-status--schedule-local',
  'Tentative Site Visit':                       'workitems-status workitems-status--tentative-site-visit',
  'Training':                                   'workitems-status workitems-status--training',
  'Travel':                                     'workitems-status workitems-status--travel',
};

const priorityColor: Record<number, string> = {
  [OrderPriority.High]: 'workitems-priority workitems-priority--high',
  [OrderPriority.Medium]: 'workitems-priority workitems-priority--medium',
  [OrderPriority.Low]: 'workitems-priority workitems-priority--low',
};

const viewPriorityColor: Record<number, string> = {
  [OrderPriority.High]: 'workitems-view-priority workitems-view-priority--high',
  [OrderPriority.Medium]: 'workitems-view-priority workitems-view-priority--medium',
  [OrderPriority.Low]: 'workitems-view-priority workitems-view-priority--low',
};

function formatTIV(value: number | null | undefined): string {
  if (value == null) return '—';
  if (value >= 1_000_000_000) return `${(value / 1_000_000_000).toFixed(1)}B`;
  if (value >= 1_000_000)     return `${(value / 1_000_000).toFixed(1)}M`;
  if (value >= 1_000)         return `${(value / 1_000).toFixed(1)}K`;
  return value.toFixed(0);
}

export default function WorkItems() {
  const [result, setResult] = useState<PagedResult<Order>>({ items: [], totalCount: 0, page: 1, pageSize: 10, totalPages: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [regionFilter, setRegionFilter] = useState('');
  const [priorityFilter, setPriorityFilter] = useState('');
  const [objectiveFilter, setObjectiveFilter] = useState('');
  const [visitTypeFilter, setVisitTypeFilter] = useState('');
  const [page, setPage] = useState(1);
  const [showForm, setShowForm] = useState(false);
  const [editOrder, setEditOrder] = useState<Order | null>(null);
  const [form, setForm] = useState<CreateOrderRequest>(emptyForm);
  const [viewOrder, setViewOrder] = useState<Order | null>(null);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [openMenuId, setOpenMenuId] = useState<number | null>(null);
  const [menuPos, setMenuPos] = useState<{ top: number; right: number } | null>(null);
  const [fieldEngineersList, setFieldEngineersList] = useState<FieldEngineer[]>([]);
  const [feInputText, setFeInputText] = useState('');
  const [feDropdownOpen, setFeDropdownOpen] = useState(false);

  const openMenu = (e: React.MouseEvent<HTMLButtonElement>, id: number) => {
    e.stopPropagation();
    if (openMenuId === id) { setOpenMenuId(null); setMenuPos(null); return; }
    const rect = e.currentTarget.getBoundingClientRect();
    setMenuPos({ top: rect.bottom + 4, right: window.innerWidth - rect.right });
    setOpenMenuId(id);
  };
  const closeMenu = () => { setOpenMenuId(null); setMenuPos(null); };

  const [relaunchOrder, setRelaunchOrder] = useState<Order | null>(null);
  const [relaunchStatus, setRelaunchStatus] = useState('');
  const [relaunchSaving, setRelaunchSaving] = useState(false);

  const RELAUNCH_STATUSES = STATUSES.filter(s => s !== 'Confirmed' && s !== 'Tentative' && s !== 'Confirmed Site Visit' && s !== 'Tentative Site Visit');

  const handleRelaunch = (o: Order) => {
    setRelaunchOrder(o);
    setRelaunchStatus('Active');
  };

  const submitRelaunch = async () => {
    if (!relaunchOrder || !relaunchStatus) return;
    setRelaunchSaving(true);
    try {
      await ordersApi.relaunch(relaunchOrder.orderID, relaunchStatus);
      toast.success('Order relaunched successfully');
      setRelaunchOrder(null);
      load();
    } catch { toast.error('Failed to relaunch order'); }
    finally { setRelaunchSaving(false); }
  };

  const [holdOrder, setHoldOrder] = useState<Order | null>(null);
  const [holdDateTime, setHoldDateTime] = useState('');
  const [holdReasonId, setHoldReasonId] = useState<number | ''>('');
  const [holdReasonsList, setHoldReasonsList] = useState<HoldReason[]>([]);
  const [holdSaving, setHoldSaving] = useState(false);

  const nowLocalISO = () => {
    const d = new Date();
    d.setSeconds(0, 0);
    return d.toISOString().slice(0, 16); // "YYYY-MM-DDTHH:mm"
  };

  const handleHold = (o: Order) => {
    setHoldOrder(o);
    setHoldDateTime(nowLocalISO());
    setHoldReasonId('');
  };

  const submitHold = async () => {
    if (!holdOrder || !holdDateTime || holdReasonId === '') return;
    setHoldSaving(true);
    try {
      await ordersApi.hold(
        holdOrder.orderID,
        new Date(holdDateTime + ':00Z').toISOString(),
        holdReasonId,
      );
      toast.success('Order put on hold');
      setHoldOrder(null);
      load();
    } catch { toast.error('Failed to put order on hold'); }
    finally { setHoldSaving(false); }
  };

  const [releaseOrder, setReleaseOrder] = useState<Order | null>(null);
  const [releaseStatus, setReleaseStatus] = useState('');
  const [releaseDateTime, setReleaseDateTime] = useState('');
  const [releaseSaving, setReleaseSaving] = useState(false);

  const RELEASE_STATUSES = STATUSES.filter(s => s !== 'On Hold');

  const handleRelease = (o: Order) => {
    setReleaseOrder(o);
    setReleaseStatus('');
    setReleaseDateTime(nowLocalISO());
  };

  const submitRelease = async () => {
    if (!releaseOrder || !releaseStatus || !releaseDateTime) return;
    setReleaseSaving(true);
    try {
      // releaseDateTime is a UTC string from nowLocalISO() (toISOString); append Z to force UTC parse
      await ordersApi.release(releaseOrder.orderID, releaseStatus, new Date(releaseDateTime + ':00Z').toISOString());
      toast.success('Order released successfully');
      setReleaseOrder(null);
      load();
    } catch { toast.error('Failed to release order'); }
    finally { setReleaseSaving(false); }
  };

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const { data } = await ordersApi.getAll({
        page, pageSize: 10,
        search: search || undefined,
        status: statusFilter || undefined,
        region: regionFilter || undefined,
        priority: priorityFilter !== '' ? Number(priorityFilter) : undefined,
        objective: objectiveFilter !== '' ? Number(objectiveFilter) : undefined,
        visitType: visitTypeFilter !== '' ? Number(visitTypeFilter) : undefined,
      });
      setResult(data);
    } finally { setLoading(false); }
  }, [page, search, statusFilter, regionFilter, priorityFilter, objectiveFilter, visitTypeFilter]);

  useEffect(() => { load(); }, [load]);

  useEffect(() => {
    fieldEngineersApi.getByUserId().then(r => setFieldEngineersList(r.data.filter(fe => fe.isActive)));
    holdReasonsApi.getAll(false).then(r => setHoldReasonsList(r.data));
  }, []);

  const openCreate = () => { setForm(emptyForm); setEditOrder(null); setShowForm(true); setError(''); setFeInputText(''); };
  const openEdit = (o: Order) => {
    setEditOrder(o);
    setForm({ clientName: o.clientName, location: o.location || '', region: o.region || '', visitType: o.visitType,
      dueDate: o.dueDate.slice(0, 10), scheduledDate: o.scheduledDate?.slice(0, 10) || '',
      status: o.status, priority: o.priority ?? OrderPriority.Medium,
      notes: o.notes || '', tiv: o.tiv, objective: o.objective, feId: o.feId });
    setShowForm(true); setError('');
    setFeInputText(fieldEngineersList.find(fe => fe.fieldEngineerID === o.feId)?.name ?? '');
  };

  const handleSave = async () => {
    if (!form.clientName || !form.dueDate) { setError('Client name and due date are required.'); return; }
    setSaving(true); setError('');
    // Strip empty strings from optional fields so they are omitted from JSON
    // (empty string "" is rejected by the backend for DateTime? and other nullable types)
    const payload: CreateOrderRequest = {
      ...form,
      orderNumber:   editOrder ? undefined : (form.orderNumber || undefined),
      scheduledDate: form.scheduledDate || undefined,
      location:      form.location      || undefined,
      region:        form.region        || undefined,
      notes:         form.notes         || undefined,
    };
    try {
      if (editOrder) {
        await ordersApi.update(editOrder.orderID, payload);
        toast.success('Order updated successfully');
      } else {
        await ordersApi.create(payload);
        toast.success('Order created successfully');
      }
      setShowForm(false); load();
    } catch (e: any) {
      const msg = e.response?.data?.message || 'Failed to save order.';
      setError(msg);
      toast.error(editOrder ? 'Failed to update order' : 'Failed to create order');
    } finally { setSaving(false); }
  };

  const [deleteConfirm, setDeleteConfirm] = useState<Order | null>(null);

  const handleDelete = async () => {
    if (!deleteConfirm) return;
    try {
      await ordersApi.delete(deleteConfirm.orderID);
      toast.success('Order deleted successfully');
    } catch {
      toast.error('Failed to delete order');
    }
    setDeleteConfirm(null);
    load();
  };

  return (
    <div className="workitems-c1">
      {/* Header */}
      <div className="workitems-c2">
        <div>
          <h1 className="workitems-c3">Work Items</h1>
          <p className="workitems-c4">Manage your scheduling orders</p>
        </div>
        <button onClick={openCreate}
          className="workitems-c5">
          <Plus size={16} /> New Order
        </button>
      </div>

      {/* Filters */}
      <div className="workitems-c6">
        <div className="workitems-c7">
          <Search size={15} className="workitems-c8" />
          <input value={search} onChange={e => { setSearch(e.target.value); setPage(1); }}
            placeholder="Search order #, client, location…"
            className="workitems-c9" />
        </div>
        <select value={statusFilter} onChange={e => { setStatusFilter(e.target.value); setPage(1); }}
          className="workitems-c10">
          <option value="">All Statuses</option>
          {STATUSES.map(s => <option key={s}>{s}</option>)}
        </select>
        <select value={regionFilter} onChange={e => { setRegionFilter(e.target.value); setPage(1); }}
          className="workitems-c10">
          <option value="">All Regions</option>
          {REGIONS.map(r => <option key={r}>{r}</option>)}
        </select>
        <select value={priorityFilter} onChange={e => { setPriorityFilter(e.target.value); setPage(1); }}
          className="workitems-c10">
          <option value="">All Priorities</option>
          <option value={OrderPriority.High}>High</option>
          <option value={OrderPriority.Medium}>Medium</option>
          <option value={OrderPriority.Low}>Low</option>
        </select>
        <select value={objectiveFilter} onChange={e => { setObjectiveFilter(e.target.value); setPage(1); }}
          className="workitems-c10">
          <option value="">All Objectives</option>
          {OBJECTIVES.map(v => <option key={v} value={v}>{String.fromCharCode(65 + v)}</option>)}
        </select>
        <select value={visitTypeFilter} onChange={e => { setVisitTypeFilter(e.target.value); setPage(1); }}
          className="workitems-c10">
          <option value="">All Visit Types</option>
          {VISIT_TYPE_OPTIONS.map(o => <option key={o.value} value={o.value}>{o.label}</option>)}
        </select>
        {(search || statusFilter || regionFilter || priorityFilter || objectiveFilter || visitTypeFilter) && (
          <button onClick={() => { setSearch(''); setStatusFilter(''); setRegionFilter(''); setPriorityFilter(''); setObjectiveFilter(''); setVisitTypeFilter(''); setPage(1); }}
            className="workitems-c11">
            <X size={13} /> Clear
          </button>
        )}
      </div>

      {/* Table */}
      <div className="workitems-c12">
        <table className="workitems-c13">
          <thead>
            <tr className="workitems-c14">
              {['Order #', 'Client', 'Location', 'Due Date', 'Status', 'Priority', 'Objective', 'Visit Type', 'TIV', 'Hours', 'Actions'].map(h => (
                <th key={h} className="workitems-c15">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {loading ? (
              <tr><td colSpan={11} className="workitems-c16">Loading…</td></tr>
            ) : result.items.length === 0 ? (
              <tr><td colSpan={11} className="workitems-c16">No orders found. Create your first order!</td></tr>
            ) : result.items.map(o => (
              <tr key={o.orderID} className="workitems-c17">
                <td className="workitems-c18">{o.orderNumber}</td>
                <td className="workitems-c19">{o.clientName}</td>
                <td className="workitems-c20">{o.location || '—'}</td>
                <td className="workitems-c21">{format(new Date(o.dueDate), 'dd MMM yyyy')}</td>
                <td className="workitems-c22" style={{minWidth:'150px'}}>
                  <span title={o.status} className={statusColor[o.status] || 'workitems-status'}>{o.status}</span>
                </td>
                <td className={o.priority != null ? priorityColor[o.priority] : 'workitems-priority workitems-priority--empty'}>
                  {o.priority != null ? PRIORITY_LABEL[o.priority] : '—'}
                </td>
                <td className="workitems-c23">
                  {o.objective != null ? String.fromCharCode(65 + o.objective) : '—'}
                </td>
                <td className="workitems-c20">{o.visitType != null ? VISIT_TYPE_LABEL[o.visitType] : '—'}</td>
                <td className="workitems-c24">${formatTIV(o.tiv)}</td>
                <td className="workitems-c21">{(o.totalTimeMinutes / 60).toFixed(1)}h</td>
                <td className="workitems-c22">
                  <div className="workitems-c25">
                    <button onClick={() => setViewOrder(o)} title="View" className="workitems-c26"><Eye size={14} /></button>
                    <button onClick={() => openEdit(o)} title="Edit" disabled={o.status === 'On Hold'}
                      className="workitems-c27"><Pencil size={14} /></button>
                    <button onClick={() => setDeleteConfirm(o)} title="Delete" className="workitems-c28"><Trash2 size={14} /></button>
                    <div className="workitems-c29">
                      {o.status !== 'Completed' && (
                        <button
                          onClick={e => openMenu(e, o.orderID)}
                          title="More actions"
                          className="workitems-c30">
                          <MoreVertical size={14} />
                        </button>
                      )}
                    </div>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>

        {/* Pagination */}
        {result.totalPages > 1 && (
          <div className="workitems-c31">
            <span className="workitems-c32">Showing {((page - 1) * 10) + 1}–{Math.min(page * 10, result.totalCount)} of {result.totalCount}</span>
            <div className="workitems-c33">
              <button disabled={page === 1} onClick={() => setPage(p => p - 1)}
                className="workitems-c34"><ChevronLeft size={14} /></button>
              <button disabled={page >= result.totalPages} onClick={() => setPage(p => p + 1)}
                className="workitems-c34"><ChevronRight size={14} /></button>
            </div>
          </div>
        )}
      </div>

      {/* Actions dropdown — rendered outside table to avoid overflow clipping */}
      {openMenuId !== null && menuPos && (() => {
        const o = result.items.find(x => x.orderID === openMenuId);
        if (!o) return null;
        return (
          <>
            <div className="workitems-c35" onClick={closeMenu} />
            <div className="workitems-c36"
              style={{ top: menuPos.top, right: menuPos.right }}>
              {(o.status === 'Confirmed' || o.status === 'Tentative' || o.status === 'Confirmed Site Visit' || o.status === 'Tentative Site Visit') && (
                <button onClick={() => { handleRelaunch(o); closeMenu(); }}
                  className="workitems-c37">
                  Relaunch
                </button>
              )}
              {(o.status !== 'On Hold' && o.status !== 'Completed') && (
                <button onClick={() => { handleHold(o); closeMenu(); }}
                  className="workitems-c38">
                  Hold
                </button>
              )}
              {o.status === 'On Hold' && (
                <button onClick={() => { handleRelease(o); closeMenu(); }}
                  className="workitems-c39">
                  Release
                </button>
              )}
            </div>
          </>
        );
      })()}

      {/* Release Modal */}
      {releaseOrder && (
        <div className="workitems-c40">
          <div className="workitems-modal--dtp">
            <div className="workitems-c42">
              <div>
                <h2 className="workitems-c43">Release Order</h2>
                <p className="workitems-c44">{releaseOrder.orderNumber} — {releaseOrder.clientName}</p>
              </div>
              <button onClick={() => setReleaseOrder(null)}><X size={20} className="workitems-c45" /></button>
            </div>
            <div className="workitems-c46">
              <div>
                <label className="workitems-c47">New Status <span className="req">*</span></label>
                <select
                  value={releaseStatus}
                  onChange={e => setReleaseStatus(e.target.value)}
                  className="workitems-c48">
                  <option value="">Select a status…</option>
                  {RELEASE_STATUSES.map(s => <option key={s}>{s}</option>)}
                </select>
              </div>
              <div>
                <label className="workitems-c47">Release Date &amp; Time <span className="req">*</span></label>
                <DateTimePicker value={releaseDateTime} onChange={setReleaseDateTime} />
              </div>
              {releaseOrder.onHoldDateTime && (() => {
                const toUtcMs = (s: string) => new Date(s.endsWith('Z') || s.includes('+') ? s : s + 'Z').getTime();
                // Truncate hold start to the minute (ignore seconds per requirement)
                const holdMs = Math.floor(toUtcMs(releaseOrder.onHoldDateTime) / 60000) * 60000;
                const releaseMs = releaseDateTime ? toUtcMs(releaseDateTime.length === 16 ? releaseDateTime + ':00Z' : releaseDateTime) : Date.now();
                const mins = Math.max(0, Math.round((releaseMs - holdMs) / 60000));
                return (
                  <p className="workitems-c49">
                    Hold duration: <span className="workitems-c50">{mins} min</span> — a time entry will be created automatically.
                  </p>
                );
              })()}
            </div>
            <div className="workitems-c51">
              <button onClick={() => setReleaseOrder(null)} className="workitems-c52">Cancel</button>
              <button onClick={submitRelease} disabled={!releaseStatus || !releaseDateTime || releaseSaving}
                className="workitems-c53">
                {releaseSaving ? 'Saving…' : 'Release Order'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Hold Modal */}
      {holdOrder && (
        <div className="workitems-c40">
          <div className="workitems-modal--dtp">
            <div className="workitems-c42">
              <div>
                <h2 className="workitems-c43">Put Order on Hold</h2>
                <p className="workitems-c44">{holdOrder.orderNumber} — {holdOrder.clientName}</p>
              </div>
              <button onClick={() => setHoldOrder(null)}><X size={20} className="workitems-c45" /></button>
            </div>
            <div className="workitems-c46">
              <div>
                <label className="workitems-c47">Hold Date &amp; Time <span className="req">*</span></label>
                <DateTimePicker value={holdDateTime} onChange={setHoldDateTime} />
              </div>
              <div>
                <label className="workitems-c47">Hold Reason <span className="req">*</span></label>
                <select
                  value={holdReasonId}
                  onChange={e => setHoldReasonId(e.target.value !== '' ? Number(e.target.value) : '')}
                  className="workitems-c54">
                  <option value="" disabled hidden>Select a reason</option>
                  {holdReasonsList.map(r => (
                    <option key={r.holdReasonID} value={r.holdReasonID}>{r.name}</option>
                  ))}
                </select>
                {holdReasonId !== '' && (() => {
                  const desc = holdReasonsList.find(r => r.holdReasonID === holdReasonId)?.description;
                  return desc ? (
                    <p className="workitems-c55">{desc}</p>
                  ) : null;
                })()}
              </div>
            </div>
            <div className="workitems-c51">
              <button onClick={() => setHoldOrder(null)} className="workitems-c52">Cancel</button>
              <button onClick={submitHold} disabled={!holdDateTime || holdReasonId === '' || holdSaving}
                className="workitems-c56">
                {holdSaving ? 'Saving…' : 'Hold Order'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Relaunch Modal */}
      {relaunchOrder && (
        <div className="workitems-c40">
          <div className="workitems-c41">
            <div className="workitems-c42">
              <div>
                <h2 className="workitems-c43">Relaunch Order</h2>
                <p className="workitems-c44">{relaunchOrder.orderNumber} — {relaunchOrder.clientName}</p>
              </div>
              <button onClick={() => setRelaunchOrder(null)}><X size={20} className="workitems-c45" /></button>
            </div>
            <div className="workitems-c57">
              <label className="workitems-c47">New Status <span className="req">*</span></label>
              <select
                value={relaunchStatus}
                onChange={e => setRelaunchStatus(e.target.value)}
                className="workitems-c58">
                <option value="">Select a status…</option>
                {RELAUNCH_STATUSES.map(s => <option key={s}>{s}</option>)}
              </select>
              <p className="workitems-c59">Relaunching will increment the relaunch counter and set the selected status.</p>
            </div>
            <div className="workitems-c51">
              <button onClick={() => setRelaunchOrder(null)} className="workitems-c52">Cancel</button>
              <button onClick={submitRelaunch} disabled={!relaunchStatus || relaunchSaving}
                className="workitems-c60">
                {relaunchSaving ? 'Saving…' : 'Relaunch'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Create/Edit Modal */}
      {showForm && (
        <div className="workitems-c40">
          <div className="workitems-c61">
            <div className="workitems-c42">
              <h2 className="workitems-c62">{editOrder ? 'Edit Order' : 'New Order'}</h2>
              <button onClick={() => setShowForm(false)}><X size={20} className="workitems-c45" /></button>
            </div>
            <div className="workitems-c63">
              {error && <div className="workitems-c64">{error}</div>}
              {/* Form fields */}
              <div className="workitems-c65">
                <label className="workitems-c66">Order Number {editOrder ? '' : '(leave blank to auto-generate)'}</label>
                <input
                  value={form.orderNumber ?? (editOrder ? editOrder.orderNumber : '')}
                  onChange={e => setForm(f => ({ ...f, orderNumber: e.target.value || undefined }))}
                  readOnly={!!editOrder}
                  className={`input ${editOrder ? 'workitems-input--readonly' : ''}`}
                  placeholder={editOrder ? '' : 'e.g. ORD-2026-0042 (optional)'}
                />
              </div>
              <div className="workitems-c65">
                <label className="workitems-c66">Client Name <span className="req">*</span></label>
                <input value={form.clientName} onChange={e => setForm(f => ({ ...f, clientName: e.target.value }))} className="workitems-c67" />
              </div>
              <div>
                <label className="workitems-c66">Location</label>
                <input value={form.location} onChange={e => setForm(f => ({ ...f, location: e.target.value }))} className="workitems-c67" placeholder="City, State" />
              </div>
              <div>
                <label className="workitems-c66">Region</label>
                <select value={form.region} onChange={e => setForm(f => ({ ...f, region: e.target.value }))} className="workitems-c67">
                  <option value="">Select Region</option>
                  {REGIONS.map(r => <option key={r}>{r}</option>)}
                </select>
              </div>
              <div>
                <label className="workitems-c66">Visit Type</label>
                <select value={form.visitType ?? ''} onChange={e => setForm(f => ({ ...f, visitType: e.target.value !== '' ? Number(e.target.value) as OrderVisitType : undefined }))} className="workitems-c67">
                  <option value="">Select Visit Type</option>
                  {VISIT_TYPE_OPTIONS.map(o => <option key={o.value} value={o.value}>{o.label}</option>)}
                </select>
              </div>
              <div>
                <label className="workitems-c66">Priority</label>
                <select value={form.priority ?? ''} onChange={e => setForm(f => ({ ...f, priority: e.target.value !== '' ? Number(e.target.value) as OrderPriority : undefined }))} className="workitems-c67">
                  <option value="">Select Priority</option>
                  <option value={OrderPriority.High}>High</option>
                  <option value={OrderPriority.Medium}>Medium</option>
                  <option value={OrderPriority.Low}>Low</option>
                </select>
              </div>
              <div>
                <label className="workitems-c66">Due Date <span className="req">*</span></label>
                <input type="date" value={form.dueDate} onChange={e => setForm(f => ({ ...f, dueDate: e.target.value }))} className="workitems-c67" />
              </div>
              <div>
                <label className="workitems-c66">Scheduled Date</label>
                <input type="date" value={form.scheduledDate} onChange={e => setForm(f => ({ ...f, scheduledDate: e.target.value }))} className="workitems-c67" />
              </div>
              <div>
                <label className="workitems-c66">Status</label>
                <select value={form.status} onChange={e => setForm(f => ({ ...f, status: e.target.value as any }))} className="workitems-c67">
                  {STATUSES.filter(s => s !== 'On Hold').map(s => <option key={s}>{s}</option>)}
                </select>
              </div>
              <div>
                <label className="workitems-c66">Objective</label>
                <select value={form.objective ?? ''} onChange={e => setForm(f => ({ ...f, objective: e.target.value !== '' ? Number(e.target.value) as OrderObjective : undefined }))} className="workitems-c67">
                  <option value="">Select Objective</option>
                  {OBJECTIVES.map(v => <option key={v} value={v}>{String.fromCharCode(65 + v)}</option>)}
                </select>
              </div>
              <div>
                <label className="workitems-c66">TIV</label>
                <input type="number" min="0" value={form.tiv ?? ''} onChange={e => setForm(f => ({ ...f, tiv: e.target.value !== '' ? Number(e.target.value) : undefined }))} className="workitems-c67" placeholder="e.g. 2500000" />
              </div>
              <div>
                <label className="workitems-c66">Field Engineer</label>
                <div className="workitems-fe-combobox">
                  <input
                    type="text"
                    value={feInputText}
                    onFocus={() => setFeDropdownOpen(true)}
                    onChange={e => {
                      setFeInputText(e.target.value);
                      setFeDropdownOpen(true);
                      if (!e.target.value) setForm(f => ({ ...f, feId: undefined }));
                    }}
                    onBlur={() => setTimeout(() => setFeDropdownOpen(false), 150)}
                    placeholder="Search field engineer…"
                    className="workitems-c67"
                    autoComplete="off"
                  />
                  {feDropdownOpen && (() => {
                    const filtered = fieldEngineersList.filter(fe =>
                      fe.name.toLowerCase().includes(feInputText.toLowerCase())
                    );
                    return (
                      <div className="workitems-fe-dropdown">
                        <button
                          type="button"
                          onMouseDown={() => { setForm(f => ({ ...f, feId: undefined })); setFeInputText(''); setFeDropdownOpen(false); }}
                          className="workitems-fe-option workitems-fe-option--none">
                          — None —
                        </button>
                        {filtered.length === 0 ? (
                          <div className="workitems-fe-empty">No engineers found</div>
                        ) : filtered.map(fe => (
                          <button
                            key={fe.fieldEngineerID}
                            type="button"
                            onMouseDown={() => {
                              setForm(f => ({ ...f, feId: fe.fieldEngineerID }));
                              setFeInputText(fe.name);
                              setFeDropdownOpen(false);
                            }}
                            className={`workitems-fe-option${form.feId === fe.fieldEngineerID ? ' workitems-fe-option--selected' : ''}`}>
                            {fe.name}
                          </button>
                        ))}
                      </div>
                    );
                  })()}
                </div>
              </div>
              <div className="workitems-c65">
                <label className="workitems-c66">Notes</label>
                <textarea rows={3} value={form.notes} onChange={e => setForm(f => ({ ...f, notes: e.target.value }))} className="workitems-c68" />
              </div>
            </div>
            <div className="workitems-c51">
              <button onClick={() => setShowForm(false)} className="workitems-c52">Cancel</button>
              <button onClick={handleSave} disabled={saving} className="workitems-c60">
                {saving ? 'Saving…' : (editOrder ? 'Update Order' : 'Create Order')}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Delete Confirmation Modal */}
      {deleteConfirm && (
        <div className="workitems-c40">
          <div className="workitems-c41">
            <div className="workitems-c42">
              <h2 className="workitems-c43">Confirm Delete</h2>
              <button onClick={() => setDeleteConfirm(null)}><X size={20} className="workitems-c69" /></button>
            </div>
            <div className="workitems-c70">
              <p className="workitems-c71">Are you sure you want to delete this order and all its time entries?</p>
              <div className="workitems-c72">
                <div className="workitems-c73">
                  <span className="workitems-c74">Order #</span>
                  <span className="workitems-c75">{deleteConfirm.orderNumber}</span>
                </div>
                <div className="workitems-c73">
                  <span className="workitems-c74">Client</span>
                  <span className="workitems-c76">{deleteConfirm.clientName}</span>
                </div>
                <div className="workitems-c73">
                  <span className="workitems-c74">Status</span>
                  <span className={statusColor[deleteConfirm.status] || 'workitems-status'}>{deleteConfirm.status}</span>
                </div>
              </div>
            </div>
            <div className="workitems-c51">
              <button onClick={() => setDeleteConfirm(null)} className="workitems-c77">Cancel</button>
              <button onClick={handleDelete} className="workitems-c78">Delete</button>
            </div>
          </div>
        </div>
      )}

      {/* View Modal */}
      {viewOrder && (
        <div className="workitems-c40">
          <div className="workitems-c61">

            {/* Header */}
            <div className="workitems-c79">
              <div className="workitems-c80">
                <span className="workitems-c81">{viewOrder.orderNumber}</span>
                <h2 className="workitems-c82">{viewOrder.clientName}</h2>
                <div className="workitems-c83">
                  <span className={statusColor[viewOrder.status] || 'workitems-status'}>{viewOrder.status}</span>
                  {viewOrder.priority != null && (
                    <span className={viewPriorityColor[viewOrder.priority]}>
                      {PRIORITY_LABEL[viewOrder.priority]} Priority
                    </span>
                  )}
                  {viewOrder.feName && (
                    <span className="workitems-c84">
                      FE: {viewOrder.feName}
                    </span>
                  )}
                </div>
              </div>
              <button onClick={() => setViewOrder(null)} className="workitems-c85">
                <X size={18} className="workitems-c86" />
              </button>
            </div>

            <div className="workitems-c87">

              {/* Key metrics row */}
              <div className="workitems-c88">
                <div className="workitems-c89">
                  <p className="workitems-c90">Objective</p>
                  <p className="workitems-c91">
                    {viewOrder.objective != null ? String.fromCharCode(65 + viewOrder.objective) : '—'}
                  </p>
                </div>
                <div className="workitems-c92">
                  <p className="workitems-c93">TIV</p>
                  <p className="workitems-c94">${formatTIV(viewOrder.tiv)}</p>
                </div>
                <div className="workitems-c95">
                  <p className="workitems-c96">Hours Logged</p>
                  <p className="workitems-c97">{(viewOrder.totalTimeMinutes / 60).toFixed(1)}h</p>
                </div>
              </div>

              {/* Relaunched Count */}
              {(viewOrder.relaunchedCount ?? 0) > 0 && (
                <div className="workitems-c98">
                  <span className="workitems-c99">{viewOrder.relaunchedCount}</span>
                  <span className="workitems-c100">
                    {viewOrder.relaunchedCount === 1 ? 'Relaunched 1 time' : `Relaunched ${viewOrder.relaunchedCount} times`}
                  </span>
                </div>
              )}

              {/* Location & Assignment */}
              <div>
                <p className="workitems-c101">Location &amp; Assignment</p>
                <div className="workitems-c102">
                  <div>
                    <p className="workitems-c103">Location</p>
                    <p className="workitems-c76">{viewOrder.location || '—'}</p>
                  </div>
                  <div>
                    <p className="workitems-c103">Region</p>
                    <p className="workitems-c76">{viewOrder.region || '—'}</p>
                  </div>
                  <div>
                    <p className="workitems-c103">Assigned Agent</p>
                    <p className="workitems-c76">{viewOrder.agentName || '—'}</p>
                  </div>
                  <div>
                    <p className="workitems-c103">Field Engineer</p>
                    <p className="workitems-c76">{viewOrder.feName || '—'}</p>
                  </div>
                  <div>
                    <p className="workitems-c103">Visit Type</p>
                    <p className="workitems-c76">{viewOrder.visitType != null ? VISIT_TYPE_LABEL[viewOrder.visitType] : '—'}</p>
                  </div>
                </div>
              </div>

              {/* Schedule */}
              <div>
                <p className="workitems-c101">Schedule</p>
                <div className="workitems-c102">
                  <div>
                    <p className="workitems-c103">Due Date</p>
                    <p className="workitems-c76">{viewOrder.dueDate ? format(new Date(viewOrder.dueDate), 'dd MMM yyyy') : '—'}</p>
                  </div>
                  <div>
                    <p className="workitems-c103">Scheduled Date</p>
                    <p className="workitems-c76">{viewOrder.scheduledDate ? format(new Date(viewOrder.scheduledDate), 'dd MMM yyyy') : '—'}</p>
                  </div>
                </div>
              </div>

              {/* Notes */}
              {viewOrder.notes && (
                <div>
                  <p className="workitems-c101">Notes</p>
                  <p className="workitems-c104">{viewOrder.notes}</p>
                </div>
              )}

              {/* Hold Info */}
              {viewOrder.status === 'On Hold' && (
                <div>
                  <p className="workitems-c101">Hold Details</p>
                  <div className="workitems-c105">
                    {viewOrder.onHoldDateTime && (
                      <div>
                        <p className="workitems-c103">On Hold Since</p>
                        <p className="workitems-c76">{format(new Date(viewOrder.onHoldDateTime), 'dd MMM yyyy, HH:mm')}</p>
                      </div>
                    )}
                    <div>
                      <p className="workitems-c103">Hold Reason</p>
                      {viewOrder.holdReasonName ? (
                        <div>
                          <p className="workitems-c76">{viewOrder.holdReasonName}</p>
                          {viewOrder.holdReasonDescription && (
                            <p className="workitems-c106">{viewOrder.holdReasonDescription}</p>
                          )}
                        </div>
                      ) : (
                        <p className="workitems-c76">—</p>
                      )}
                    </div>
                  </div>
                </div>
              )}

            </div>

            <div className="workitems-c107">
              <button onClick={() => setViewOrder(null)}
                className="workitems-c52">
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
