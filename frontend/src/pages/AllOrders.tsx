import { useState, useEffect, useCallback } from 'react';
import { toast } from 'sonner';
import { ordersApi, adminApi } from '../services/api';
import type { Order, PagedResult, AppUser } from '../types';
import { PRIORITY_LABEL, OrderPriority, VISIT_TYPE_LABEL, VISIT_TYPE_OPTIONS } from '../types';
import { Search, ChevronLeft, ChevronRight, Download, Eye, X } from 'lucide-react';
import { format } from 'date-fns';
import { timeEntriesApi } from '../services/api';
import type { TimeEntry } from '../types';
import './AllOrders.css';

const STATUSES = [
  '', 'Active', 'In Progress', 'Confirmed', 'Tentative', 'Completed', 'On Hold', 'Cancelled',
  'Confirmed Site Visit', 'Confirmed Site Visit – Agenda to be sent',
  'Office based', 'Out of Office', 'Preplanning Site Visit',
  'Report Writing', 'Schedule Local Visits', 'Tentative Site Visit',
  'Training', 'Travel',
];
const REGIONS  = ['', 'EMEA', 'APAC'];

function formatTIV(value: number | null | undefined): string {
  if (value == null) return '—';
  if (value >= 1_000_000_000) return `${(value / 1_000_000_000).toFixed(1)}B`;
  if (value >= 1_000_000)     return `${(value / 1_000_000).toFixed(1)}M`;
  if (value >= 1_000)         return `${(value / 1_000).toFixed(1)}K`;
  return value.toFixed(0);
}

const statusColor: Record<string, string> = {
  'Active':      'allorders-status allorders-status--active',
  'In Progress': 'allorders-status allorders-status--inprogress',
  'Confirmed':   'allorders-status allorders-status--confirmed',
  'Tentative':   'allorders-status allorders-status--tentative',
  'Completed':   'allorders-status allorders-status--completed',
  'On Hold':     'allorders-status allorders-status--onhold',
  'Cancelled':   'allorders-status allorders-status--cancelled',
  'Confirmed Site Visit':                       'allorders-status allorders-status--confirmed-site-visit',
  'Confirmed Site Visit – Agenda to be sent':   'allorders-status allorders-status--confirmed-agenda',
  'Office based':                               'allorders-status allorders-status--office-based',
  'Out of Office':                              'allorders-status allorders-status--out-of-office',
  'Preplanning Site Visit':                     'allorders-status allorders-status--preplanning',
  'Report Writing':                             'allorders-status allorders-status--report-writing',
  'Schedule Local Visits':                      'allorders-status allorders-status--schedule-local',
  'Tentative Site Visit':                       'allorders-status allorders-status--tentative-site-visit',
  'Training':                                   'allorders-status allorders-status--training',
  'Travel':                                     'allorders-status allorders-status--travel',
};

const priorityColor: Record<number, string> = {
  [OrderPriority.High]: 'allorders-priority allorders-priority--high',
  [OrderPriority.Medium]: 'allorders-priority allorders-priority--medium',
  [OrderPriority.Low]: 'allorders-priority allorders-priority--low',
};

const drawerPriorityColor: Record<number, string> = {
  [OrderPriority.High]: 'allorders-drawer-priority allorders-drawer-priority--high',
  [OrderPriority.Medium]: 'allorders-drawer-priority allorders-drawer-priority--medium',
  [OrderPriority.Low]: 'allorders-drawer-priority allorders-drawer-priority--low',
};

export default function AllOrders() {
  const [result, setResult] = useState<PagedResult<Order>>({ items: [], totalCount: 0, page: 1, pageSize: 15, totalPages: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [region, setRegion] = useState('');
  const [page, setPage] = useState(1);
  const [viewOrder, setViewOrder] = useState<Order | null>(null);
  const [orderEntries, setOrderEntries] = useState<TimeEntry[]>([]);
  const [loadingEntries, setLoadingEntries] = useState(false);
  const [exporting, setExporting] = useState(false);
  const [agents, setAgents] = useState<AppUser[]>([]);
  const [agentFilter, setAgentFilter] = useState('');
  const [priorityFilter, setPriorityFilter] = useState('');
  const [objectiveFilter, setObjectiveFilter] = useState('');
  const [visitTypeFilter, setVisitTypeFilter] = useState('');

  const handleExport = async () => {
    setExporting(true);
    try {
      await adminApi.exportOrders({ status: status || undefined, region: region || undefined });
      toast.success('Export downloaded successfully');
    } catch {
      toast.error('Export failed. Please try again.');
    } finally {
      setExporting(false);
    }
  };

  useEffect(() => {
    adminApi.getUsers().then(r => setAgents(r.data.filter(u => u.role === 'Agent' && u.isActive)));
  }, []);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const { data } = await ordersApi.getAll({
        page, pageSize: 15,
        search: search || undefined,
        status: status || undefined,
        region: region || undefined,
        agentId: agentFilter ? Number(agentFilter) : undefined,
        priority: priorityFilter ? Number(priorityFilter) : undefined,
        objective: objectiveFilter !== '' ? Number(objectiveFilter) : undefined,
        visitType: visitTypeFilter !== '' ? Number(visitTypeFilter) : undefined,
      });
      setResult(data);
    } finally { setLoading(false); }
  }, [page, search, status, region, agentFilter, priorityFilter, objectiveFilter, visitTypeFilter]);

  useEffect(() => { load(); }, [load]);

  const openView = async (order: Order) => {
    setViewOrder(order);
    setLoadingEntries(true);
    try {
      const { data } = await timeEntriesApi.getAll({ orderId: order.orderID });
      setOrderEntries(data);
    } finally { setLoadingEntries(false); }
  };

  return (
    <div className="allorders-c1">
      <div className="allorders-c2">
        <div>
          <h1 className="allorders-c3">All Orders</h1>
          <p className="allorders-c4">Team-wide order visibility</p>
        </div>
        <button onClick={handleExport} disabled={exporting}
          className="allorders-c5">
          <Download size={16} /> {exporting ? 'Exporting…' : 'Export Excel'}
        </button>
      </div>

      {/* Filters */}
      <div className="allorders-c6">
        <div className="allorders-c7">
          <Search size={15} className="allorders-c8" />
          <input value={search} onChange={e => { setSearch(e.target.value); setPage(1); }}
            placeholder="Search order number, client…"
            className="allorders-c9" />
        </div>
        <select value={status} onChange={e => { setStatus(e.target.value); setPage(1); }}
          className="allorders-c10">
          {STATUSES.map(s => <option key={s} value={s}>{s || 'All Statuses'}</option>)}
        </select>
        <select value={region} onChange={e => { setRegion(e.target.value); setPage(1); }}
          className="allorders-c10">
          {REGIONS.map(r => <option key={r} value={r}>{r || 'All Regions'}</option>)}
        </select>
        <select value={agentFilter} onChange={e => { setAgentFilter(e.target.value); setPage(1); }}
          className="allorders-c10">
          <option value="">All Agents</option>
          {agents.map(a => <option key={a.userID} value={a.userID}>{a.fullName}</option>)}
        </select>
        <select value={priorityFilter} onChange={e => { setPriorityFilter(e.target.value); setPage(1); }}
          className="allorders-c10">
          <option value="">All Priorities</option>
          <option value={OrderPriority.High}>High</option>
          <option value={OrderPriority.Medium}>Medium</option>
          <option value={OrderPriority.Low}>Low</option>
        </select>
        <select value={objectiveFilter} onChange={e => { setObjectiveFilter(e.target.value); setPage(1); }}
          className="allorders-c10">
          <option value="">All Objectives</option>
          {[0, 1, 2, 3, 4, 5].map(i => (
            <option key={i} value={i}>{String.fromCharCode(65 + i)}</option>
          ))}
        </select>
        <select value={visitTypeFilter} onChange={e => { setVisitTypeFilter(e.target.value); setPage(1); }}
          className="allorders-c10">
          <option value="">All Visit Types</option>
          {VISIT_TYPE_OPTIONS.map(o => <option key={o.value} value={o.value}>{o.label}</option>)}
        </select>
        {(search || status || region || agentFilter || priorityFilter || objectiveFilter || visitTypeFilter) && (
          <button
            onClick={() => { setSearch(''); setStatus(''); setRegion(''); setAgentFilter(''); setPriorityFilter(''); setObjectiveFilter(''); setVisitTypeFilter(''); setPage(1); }}
            className="allorders-c11">
            <X size={14} /> Clear
          </button>
        )}
      </div>

      {/* Table */}
      <div className="allorders-c12">
        <table className="allorders-c13">
          <thead>
            <tr className="allorders-c14">
              {['Order #', 'Client', 'Agent', 'Region', 'Visit Type', 'Due Date', 'Status', 'Priority', 'Objective', 'Hours', ''].map(h => (
                <th key={h} className="allorders-c15">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {loading ? (
              <tr><td colSpan={11} className="allorders-c16">Loading…</td></tr>
            ) : result.items.length === 0 ? (
              <tr><td colSpan={11} className="allorders-c16">No orders found</td></tr>
            ) : result.items.map(o => (
              <tr key={o.orderID} className="allorders-c17">
                <td className="allorders-c18">{o.orderNumber}</td>
                <td className="allorders-c19">{o.clientName}</td>
                <td className="allorders-c20">{o.agentName}</td>
                <td className="allorders-c21">{o.region || '—'}</td>
                <td className="allorders-c21">{o.visitType != null ? VISIT_TYPE_LABEL[o.visitType] : '—'}</td>
                <td className="allorders-c22">{format(new Date(o.dueDate), 'dd MMM yyyy')}</td>
                <td className="allorders-c23" style={{minWidth:'150px'}}>
                  <span title={o.status} className={statusColor[o.status] || 'allorders-status'}>{o.status}</span>
                </td>
                <td className={o.priority != null ? priorityColor[o.priority] : 'allorders-priority allorders-priority--empty'}>
                  {o.priority != null ? PRIORITY_LABEL[o.priority] : '—'}
                </td>
                <td className="allorders-c24">
                  {o.objective != null ? String.fromCharCode(65 + o.objective) : '—'}
                </td>
                <td className="allorders-c25">{(o.totalTimeMinutes / 60).toFixed(1)}h</td>
                <td className="allorders-c23">
                  <button onClick={() => openView(o)} className="allorders-c26"><Eye size={14} /></button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>

        {/* Pagination */}
        {result.totalPages > 1 && (
          <div className="allorders-c27">
            <span className="allorders-c28">{result.totalCount} total orders</span>
            <div className="allorders-c29">
              <button disabled={page === 1} onClick={() => setPage(p => p - 1)}
                className="allorders-c30"><ChevronLeft size={14} /></button>
              <span className="allorders-c31">Page {page} of {result.totalPages}</span>
              <button disabled={page >= result.totalPages} onClick={() => setPage(p => p + 1)}
                className="allorders-c30"><ChevronRight size={14} /></button>
            </div>
          </div>
        )}
      </div>

      {/* Order detail drawer */}
      {viewOrder && (
        <div className="allorders-c32">
          <div className="allorders-c33">

            {/* Header */}
            <div className="allorders-c34">
              <div className="allorders-c35">
                <span className="allorders-c36">{viewOrder.orderNumber}</span>
                <h2 className="allorders-c37">{viewOrder.clientName}</h2>
                <div className="allorders-c38">
                  <span className={statusColor[viewOrder.status] || 'allorders-status'}>{viewOrder.status}</span>
                  {viewOrder.priority != null && (
                    <span className={drawerPriorityColor[viewOrder.priority]}>
                      {PRIORITY_LABEL[viewOrder.priority]} Priority
                    </span>
                  )}
                  {viewOrder.feName && (
                    <span className="allorders-c39">
                      FE: {viewOrder.feName}
                    </span>
                  )}
                </div>
              </div>
              <button onClick={() => setViewOrder(null)} className="allorders-c40">
                <X size={18} className="allorders-c41" />
              </button>
            </div>

            <div className="allorders-c42">

              {/* Key metrics */}
              <div className="allorders-c43">
                <div className="allorders-c44">
                  <p className="allorders-c45">Objective</p>
                  <p className="allorders-c46">
                    {viewOrder.objective != null ? String.fromCharCode(65 + viewOrder.objective) : '—'}
                  </p>
                </div>
                <div className="allorders-c47">
                  <p className="allorders-c48">TIV</p>
                  <p className="allorders-c49">${formatTIV(viewOrder.tiv)}</p>
                </div>
                <div className="allorders-c50">
                  <p className="allorders-c51">Hours Logged</p>
                  <p className="allorders-c52">{(viewOrder.totalTimeMinutes / 60).toFixed(1)}h</p>
                </div>
              </div>

              {/* Relaunch banner */}
              {(viewOrder.relaunchedCount ?? 0) > 0 && (
                <div className="allorders-c53">
                  <span className="allorders-c54">{viewOrder.relaunchedCount}</span>
                  <span className="allorders-c55">
                    {viewOrder.relaunchedCount === 1 ? 'Relaunched 1 time' : `Relaunched ${viewOrder.relaunchedCount} times`}
                  </span>
                </div>
              )}

              {/* Assignment & Schedule */}
              <div>
                <div className="allorders-timeline-header">
                  <span className="allorders-timeline-header-accent"></span>
                  <span className="allorders-timeline-header-title">Assignment &amp; Schedule</span>
                </div>
                <div className="allorders-c57">
                  <div>
                    <p className="allorders-c58">Agent</p>
                    <p className="allorders-c59">{viewOrder.agentName || '—'}</p>
                  </div>
                  <div>
                    <p className="allorders-c58">Field Engineer</p>
                    <p className="allorders-c59">{viewOrder.feName || '—'}</p>
                  </div>
                  <div>
                    <p className="allorders-c58">Region</p>
                    <p className="allorders-c59">{viewOrder.region || '—'}</p>
                  </div>
                  <div>
                    <p className="allorders-c58">Visit Type</p>
                    <p className="allorders-c59">{viewOrder.visitType != null ? VISIT_TYPE_LABEL[viewOrder.visitType] : '—'}</p>
                  </div>
                  <div>
                    <p className="allorders-c58">Due Date</p>
                    <p className="allorders-c59">{format(new Date(viewOrder.dueDate), 'dd MMM yyyy')}</p>
                  </div>
                  {viewOrder.scheduledDate && (
                    <div>
                      <p className="allorders-c58">Scheduled Date</p>
                      <p className="allorders-c59">{format(new Date(viewOrder.scheduledDate), 'dd MMM yyyy')}</p>
                    </div>
                  )}
                </div>
              </div>

              {/* On Hold Details */}
              {viewOrder.status === 'On Hold' && (
                <div>
                  <div className="allorders-timeline-header">
                    <span className="allorders-timeline-header-accent"></span>
                    <span className="allorders-timeline-header-title">On Hold Details</span>
                  </div>
                  <div className="allorders-c60">
                    {viewOrder.onHoldDateTime && (
                      <div>
                        <p className="allorders-c61">On Hold Since</p>
                        <p className="allorders-c59">{format(new Date(viewOrder.onHoldDateTime), 'dd MMM yyyy, HH:mm')}</p>
                      </div>
                    )}
                    <div>
                      <p className="allorders-c61">Hold Reason</p>
                      {viewOrder.holdReasonName ? (
                        <div>
                          <p className="allorders-c59">{viewOrder.holdReasonName}</p>
                          {viewOrder.holdReasonDescription && (
                            <p className="allorders-c62">{viewOrder.holdReasonDescription}</p>
                          )}
                        </div>
                      ) : (
                        <p className="allorders-c59">—</p>
                      )}
                    </div>
                  </div>
                </div>
              )}

              {/* Notes */}
              {viewOrder.notes && (
                <div>
                  <div className="allorders-timeline-header">
                    <span className="allorders-timeline-header-accent"></span>
                    <span className="allorders-timeline-header-title">Notes</span>
                  </div>
                  <p className="allorders-c63">{viewOrder.notes}</p>
                </div>
              )}

              {/* Time Entry History */}
              <div>
                <div className="allorders-timeline-header">
                  <span className="allorders-timeline-header-accent"></span>
                  <span className="allorders-timeline-header-title">Time Entry History</span>
                  {!loadingEntries && orderEntries.length > 0 && (
                    <span className="allorders-timeline-header-badge">{orderEntries.length}</span>
                  )}
                </div>
                {loadingEntries ? (
                  <div className="allorders-c64">Loading…</div>
                ) : orderEntries.length === 0 ? (
                  <div className="allorders-c64">No time entries recorded yet.</div>
                ) : (
                  <div className="allorders-timeline">
                    {orderEntries.map(e => {
                      const isHold = e.activityName === 'Hold';
                      return (
                        <div key={e.entryID} className="allorders-timeline-item">
                          <div className="allorders-c67">{format(new Date(e.entryDate), 'dd MMM')}</div>
                          <div className="allorders-timeline-spine">
                            <div className={`allorders-timeline-dot ${isHold ? 'allorders-timeline-dot--hold' : 'allorders-timeline-dot--normal'}`}></div>
                            <div className="allorders-timeline-line"></div>
                          </div>
                          <div className={`allorders-entry-card ${isHold ? 'allorders-entry-card--hold' : 'allorders-entry-card--normal'}`}>
                            <div className="allorders-c68">
                              <div className={isHold ? 'allorders-entry-title allorders-entry-title--hold' : 'allorders-entry-title allorders-entry-title--normal'}>
                                {e.activityName}{e.subActivityName ? ` › ${e.subActivityName}` : ''}
                              </div>
                              <div className={isHold ? 'allorders-entry-duration allorders-entry-duration--hold' : 'allorders-entry-duration allorders-entry-duration--normal'}>
                                {e.durationMinutes
                                  ? (() => {
                                      const h = Math.floor(e.durationMinutes / 60);
                                      const m = e.durationMinutes % 60;
                                      if (h === 0) return `${m}m`;
                                      if (m === 0) return `${h}h`;
                                      return `${h}h ${m}m`;
                                    })()
                                  : '—'}
                              </div>
                            </div>
                            {e.workDescription && <p className="allorders-c69">{e.workDescription}</p>}
                            {e.isEdited && <p className="allorders-c70">Edited: {e.editReason}</p>}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                )}
              </div>

            </div>
          </div>
        </div>
      )}
    </div>
  );
}
