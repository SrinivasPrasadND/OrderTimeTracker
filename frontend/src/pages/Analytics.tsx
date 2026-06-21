import { useState, useEffect, useCallback, useMemo } from 'react';
import { analyticsApi, aiApi, adminApi } from '../services/api';
import type {
  DashboardOverview,
  ActivityTimeBreakdown,
  OrderEffortSummary,
  AgentProductivity,
  DailyTrend,
  BottleneckActivity,
  AnalyticsFilter,
  AiQueryResponse,
  AppUser,
} from '../types';
import { VISIT_TYPE_LABEL } from '../types';
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer,
  PieChart, Pie, Cell, LineChart, Line, Legend
} from 'recharts';
import {
  TrendingUp,
  Clock,
  Users,
  FileText,
  AlertTriangle,
  PieChart as PieIcon,
  BarChart2,
  Activity,
  PauseCircle,
  Sparkles,
  X,
  Bot,
  User,
  Send,
  Loader2,
} from 'lucide-react';
import './Analytics.css';

const COLORS = ['#6366f1', '#06b6d4', '#10b981', '#f59e0b', '#ef4444', '#8b5cf6', '#ec4899', '#14b8a6'];

const fmtMin = (m: number) => m >= 60 ? `${(m / 60).toFixed(1)}h` : `${m}m`;

type TabId = 'activity' | 'trends' | 'orders' | 'team' | 'bottlenecks';

const TABS: { id: TabId; label: string; icon: React.ReactNode }[] = [
  { id: 'activity',    label: 'Activity',    icon: <PieIcon size={15} /> },
  { id: 'trends',      label: 'Trends',      icon: <Activity size={15} /> },
  { id: 'orders',      label: 'Orders',      icon: <BarChart2 size={15} /> },
  { id: 'team',        label: 'Team',        icon: <Users size={15} /> },
  { id: 'bottlenecks', label: 'Bottlenecks', icon: <AlertTriangle size={15} /> },
];

type AiChatMessage = {
  id: string;
  role: 'user' | 'assistant';
  text: string;
  meta?: string;
  payload?: AiQueryResponse;
};

const SUGGESTED_QUESTIONS = [
  'Why are orders on hold?',
  'Which activity is causing the most delays?',
  'Show me agent performance this week',
  'Compare this week with last week',
];

export default function Analytics() {
  const [overview, setOverview] = useState<DashboardOverview | null>(null);
  const [activityData, setActivityData] = useState<ActivityTimeBreakdown[]>([]);
  const [effortOrders, setEffortOrders] = useState<OrderEffortSummary[]>([]);
  const [agentData, setAgentData] = useState<AgentProductivity[]>([]);
  const [trends, setTrends] = useState<DailyTrend[]>([]);
  const [bottlenecks, setBottlenecks] = useState<BottleneckActivity[]>([]);
  const [loading, setLoading] = useState(true);
  const [filter, setFilter] = useState<AnalyticsFilter>({});
  const [agents, setAgents] = useState<AppUser[]>([]);
  const [activeTab, setActiveTab] = useState<TabId>('activity');
  const [isAiOpen, setIsAiOpen] = useState(false);
  const [askInput, setAskInput] = useState('');
  const [aiLoading, setAiLoading] = useState(false);
  const [aiMessages, setAiMessages] = useState<AiChatMessage[]>([]);

  useEffect(() => {
    adminApi.getUsers().then(r => setAgents(r.data.filter(u => u.role === 'Agent' && u.isActive)));
  }, []);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const [ov, act, eff, agn, tr, bn] = await Promise.all([
        analyticsApi.getOverview(filter),
        analyticsApi.getTimeByActivity(filter),
        analyticsApi.getHighEffortOrders(filter, 10),
        analyticsApi.getAgentProductivity(filter),
        analyticsApi.getDailyTrends(filter),
        analyticsApi.getBottlenecks(filter),
      ]);
      setOverview(ov.data);
      setActivityData(act.data);
      setEffortOrders(eff.data);
      setAgentData(agn.data);
      setTrends(tr.data);
      setBottlenecks(bn.data);
    } finally { setLoading(false); }
  }, [filter]);

  useEffect(() => { load(); }, [load]);

  const keyInsights = useMemo(() => {
    const holdShare = overview && overview.totalOrders > 0
      ? Math.round((overview.onHoldOrders / overview.totalOrders) * 100)
      : null;
    const topActivity = activityData.length > 0
      ? activityData.reduce((best, current) => (current.totalMinutes > best.totalMinutes ? current : best), activityData[0])
      : null;
    const topAgent = agentData.length > 0
      ? agentData.reduce((best, current) => (current.totalMinutes > best.totalMinutes ? current : best), agentData[0])
      : null;

    return {
      holdShare,
      topActivity,
      topAgent,
    };
  }, [overview, activityData, agentData]);

  const submitAiQuestion = async (questionRaw: string) => {
    const question = questionRaw.trim();
    if (!question || aiLoading) {
      return;
    }

    const userMessage: AiChatMessage = {
      id: `${Date.now()}-user`,
      role: 'user',
      text: question,
    };

    setAiMessages(prev => [...prev, userMessage]);
    setAiLoading(true);
    setAskInput('');

    try {
      const response = await aiApi.ask({
        question,
        context: {
          source: 'analytics-panel',
          activeTab,
          filters: filter,
        },
      });

      const data = response.data;
      const summary = data.natural_language_response || 'No summary returned.';

      const assistantMessage: AiChatMessage = {
        id: `${Date.now()}-assistant`,
        role: 'assistant',
        text: summary,
        meta: `${data.row_count} rows · ${data.execution_ms} ms`,
        payload: data,
      };

      setAiMessages(prev => [...prev, assistantMessage]);
    } catch (error: any) {
      const fallback = error?.response?.data?.message || error?.response?.data?.detail || 'AI request failed. Please try again.';
      const assistantMessage: AiChatMessage = {
        id: `${Date.now()}-assistant-error`,
        role: 'assistant',
        text: fallback,
      };
      setAiMessages(prev => [...prev, assistantMessage]);
    } finally {
      setAiLoading(false);
    }
  };

  if (loading && !overview) {
    return <div className="analytics-c1">Loading analytics...</div>;
  }

  const isFiltered = !!(filter.fromDate || filter.toDate || filter.region || filter.agentID);

  return (
    <div className="analytics-shell">
      <div className={`analytics-c2 ${isAiOpen ? 'analytics-c2--with-ai' : ''}`}>
      {/* Refresh overlay – shown while re-loading with existing data */}
      {loading && overview && (
        <div className="analytics-reload-overlay" aria-live="polite" aria-label="Updating data">
          <span className="analytics-reload-spinner" />
          <span className="analytics-reload-text">Updating…</span>
        </div>
      )}
      {/* Header */}
      <div className="analytics-c3">
        <div>
          <h1 className="analytics-c4">Analytics & Reports</h1>
          <p className="analytics-c5">Team performance & order insights</p>
        </div>
        <div className="analytics-c6">
          <div className="analytics-c53">
            <label htmlFor="analytics-from-date" className="analytics-c54">From</label>
            <input
              id="analytics-from-date"
              type="date"
              placeholder="From"
              value={filter.fromDate || ''}
              onChange={e => setFilter(f => ({ ...f, fromDate: e.target.value || undefined }))}
              className="analytics-c55"
            />
          </div>
          <div className="analytics-c53">
            <label htmlFor="analytics-to-date" className="analytics-c54">To</label>
            <input
              id="analytics-to-date"
              type="date"
              placeholder="To"
              value={filter.toDate || ''}
              onChange={e => setFilter(f => ({ ...f, toDate: e.target.value || undefined }))}
              className="analytics-c55"
            />
          </div>
          <select value={filter.region || ''} onChange={e => setFilter(f => ({ ...f, region: e.target.value || undefined }))}
            className="analytics-c55 analytics-c56">
            <option value="">All Regions</option>
            {['EMEA', 'APAC'].map(r => <option key={r}>{r}</option>)}
          </select>
          <select value={filter.agentID ?? ''} onChange={e => setFilter(f => ({ ...f, agentID: e.target.value ? Number(e.target.value) : undefined }))}
            className="analytics-c55 analytics-c56">
            <option value="">All Agents</option>
            {agents.map(a => <option key={a.userID} value={a.userID}>{a.fullName}</option>)}
          </select>
          <button onClick={() => setFilter({})} className="analytics-c8 analytics-c57">Reset</button>
          <button
            onClick={() => setIsAiOpen(prev => !prev)}
            className="analytics-ai-toggle"
            aria-expanded={isAiOpen}
            aria-controls="analytics-ai-panel"
          >
            <Sparkles size={15} />
            Ask AI
          </button>
        </div>
      </div>

      {/* KPI Cards – always visible */}
      {overview && (
        <div className="analytics-kpi-section">
          {isFiltered && (
            <div className="analytics-kpi-filter-banner">
              <span className="analytics-kpi-filter-label">Filtered</span>
              {filter.fromDate && <span className="analytics-kpi-filter-range">{filter.fromDate}</span>}
              {filter.fromDate && filter.toDate && <span className="analytics-kpi-filter-arrow">→</span>}
              {filter.toDate && <span className="analytics-kpi-filter-range">{filter.toDate}</span>}
              {filter.region && <span className="analytics-kpi-filter-chip">{filter.region}</span>}
              {filter.agentID && <span className="analytics-kpi-filter-chip">{agents.find(a => a.userID === filter.agentID)?.fullName ?? 'Agent'}</span>}
              <span className="analytics-kpi-filter-note">· order creation dates</span>
            </div>
          )}
          <div className="analytics-c9">
            {[
              { label: 'Total Orders',  value: overview.totalOrders,            icon: <FileText size={20} />,    color: 'analytics-kpi-icon analytics-kpi-icon--total' },
              { label: 'Active Orders', value: overview.activeOrders,            icon: <TrendingUp size={20} />,  color: 'analytics-kpi-icon analytics-kpi-icon--active' },
              { label: 'On Hold',       value: overview.onHoldOrders,            icon: <PauseCircle size={20} />, color: 'analytics-kpi-icon analytics-kpi-icon--hold' },
              { label: 'Total Time',    value: fmtMin(overview.totalTimeMinutes), icon: <Clock size={20} />,      color: 'analytics-kpi-icon analytics-kpi-icon--time' },
              { label: 'Team Agents',   value: overview.totalAgents,             icon: <Users size={20} />,       color: 'analytics-kpi-icon analytics-kpi-icon--agents' },
            ].map(kpi => (
              <div key={kpi.label} className={`analytics-c10${isFiltered ? ' analytics-c10--filtered' : ''}`}>
                <div className={kpi.color}>{kpi.icon}</div>
                <div>
                  <div className="analytics-c4">{kpi.value}</div>
                  <div className="analytics-c11">{kpi.label}</div>
                  {(filter.fromDate || filter.toDate) && (
                    <div className="analytics-kpi-date-range">
                      {filter.fromDate && filter.toDate
                        ? `${filter.fromDate} – ${filter.toDate}`
                        : filter.fromDate
                          ? `from ${filter.fromDate}`
                          : `to ${filter.toDate}`}
                    </div>
                  )}
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Tab Bar */}
      <div className="analytics-c12">
        {TABS.map(tab => (
          <button
            key={tab.id}
            onClick={() => setActiveTab(tab.id)}
            className={`analytics-tab-btn ${activeTab === tab.id ? 'analytics-tab-btn--active' : 'analytics-tab-btn--inactive'}`}
          >
            {tab.icon}
            {tab.label}
          </button>
        ))}
      </div>

      {/* Tab content – fades while reloading */}
      <div className={loading ? 'analytics-content-loading' : undefined}>

      {/* Tab: Activity */}
      {activeTab === 'activity' && (
        <div className="analytics-c13">
          <div className="analytics-c14">
            <h2 className="analytics-c15">Time Distribution by Activity</h2>
            {activityData.length === 0 ? <div className="analytics-c16">No data</div> : (
              <div className="analytics-c17">
                <ResponsiveContainer width="100%" height={260}>
                  <PieChart>
                    <Pie data={activityData} dataKey="totalMinutes" nameKey="activityName" cx="50%" cy="50%" outerRadius={100} labelLine={false}>
                      {activityData.map((_, i) => <Cell key={i} fill={COLORS[i % COLORS.length]} />)}
                    </Pie>
                    <Tooltip formatter={(v) => fmtMin(Number(v))} />
                  </PieChart>
                </ResponsiveContainer>
                <div className="analytics-c18">
                  {activityData.map((d, i) => (
                    <div key={d.activityName} className="analytics-c19">
                      <span className="analytics-c20" style={{ background: COLORS[i % COLORS.length] }} />
                      <span className="analytics-c21">{d.activityName}</span>
                      <span className="analytics-c22">{fmtMin(d.totalMinutes)}</span>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>

          <div className="analytics-c14">
            <h2 className="analytics-c15">Average Time per Activity</h2>
            {activityData.length === 0 ? <div className="analytics-c16">No data</div> : (
              <ResponsiveContainer width="100%" height={300}>
                <BarChart data={activityData.map(a => ({ ...a, avg: +(a.avgMinutes).toFixed(0) }))}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f1f5f9" />
                  <XAxis dataKey="activityName" tick={{ fontSize: 9 }} tickFormatter={n => n.split('/')[0].trim().slice(0, 10)} />
                  <YAxis tick={{ fontSize: 10 }} unit="m" />
                  <Tooltip formatter={(v) => [`${v}m`, 'Avg Duration']} />
                  <Bar dataKey="avg" name="Avg Minutes" radius={[4, 4, 0, 0]}>
                    {activityData.map((_, i) => <Cell key={i} fill={COLORS[i % COLORS.length]} />)}
                  </Bar>
                </BarChart>
              </ResponsiveContainer>
            )}
          </div>
        </div>
      )}

      {/* Tab: Trends */}
      {activeTab === 'trends' && (
        <div className="analytics-c14">
          <h2 className="analytics-c15">Daily Time Trend</h2>
          {trends.length === 0 ? <div className="analytics-c23">No trend data</div> : (
            <ResponsiveContainer width="100%" height={380}>
              <LineChart data={trends.map(t => ({ ...t, hours: +(t.totalMinutes / 60).toFixed(1) }))}>
                <CartesianGrid strokeDasharray="3 3" stroke="#f1f5f9" />
                <XAxis dataKey="date" tick={{ fontSize: 10 }} tickFormatter={d => d.slice(5)} />
                <YAxis tick={{ fontSize: 10 }} unit="h" />
                <Tooltip formatter={(v) => [`${v}h`, 'Hours']} />
                <Line type="monotone" dataKey="hours" stroke="#6366f1" strokeWidth={2} dot={{ r: 3 }} activeDot={{ r: 5 }} />
              </LineChart>
            </ResponsiveContainer>
          )}
        </div>
      )}

      {/* Tab: Orders */}
      {activeTab === 'orders' && (
        <div className="analytics-c14">
          <h2 className="analytics-c24">Top High-Effort Orders</h2>
          <p className="analytics-c25">Orders with most hours logged</p>
          {effortOrders.length === 0 ? <div className="analytics-c16">No data</div> : (
            <ResponsiveContainer width="100%" height={320}>
              <BarChart data={effortOrders.map(o => ({ ...o, hours: +(o.totalMinutes / 60).toFixed(1) }))} layout="vertical" margin={{ left: 10 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#f1f5f9" />
                <XAxis type="number" tick={{ fontSize: 10 }} unit="h" />
                <YAxis type="category" dataKey="orderNumber" tick={{ fontSize: 10 }} width={90} />
                <Tooltip formatter={(v, _n, p: any) => [`${v}h - ${p?.payload?.clientName ?? ''}`, 'Hours']} />
                <Bar dataKey="hours" fill="#6366f1" radius={[0, 4, 4, 0]}>
                  {effortOrders.map((_, i) => <Cell key={i} fill={COLORS[i % COLORS.length]} />)}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>
      )}

      {/* Tab: Team */}
      {activeTab === 'team' && (
        <div className="analytics-c14">
          <h2 className="analytics-c24">Agent Productivity</h2>
          <p className="analytics-c25">Hours logged & orders handled per agent</p>
          {agentData.length === 0 ? <div className="analytics-c23">No data</div> : (
            <ResponsiveContainer width="100%" height={380}>
              <BarChart data={agentData.map(a => ({ ...a, hours: +(a.totalMinutes / 60).toFixed(1) }))}>
                <CartesianGrid strokeDasharray="3 3" stroke="#f1f5f9" />
                <XAxis dataKey="agentName" tick={{ fontSize: 10 }} tickFormatter={n => n.split(' ')[0]} />
                <YAxis yAxisId="left" tick={{ fontSize: 10 }} unit="h" />
                <YAxis yAxisId="right" orientation="right" tick={{ fontSize: 10 }} />
                <Tooltip />
                <Legend iconSize={10} wrapperStyle={{ fontSize: 11 }} />
                <Bar yAxisId="left" dataKey="hours" name="Total Hours" fill="#6366f1" radius={[4, 4, 0, 0]} />
                <Bar yAxisId="right" dataKey="orderCount" name="Orders" fill="#06b6d4" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          )}
        </div>
      )}

      {/* Tab: Bottlenecks */}
      {activeTab === 'bottlenecks' && (
        <div className="analytics-c14">
          <div className="analytics-c26">
            <AlertTriangle size={16} className="analytics-c27" />
            <h2 className="analytics-c22">Activity Bottlenecks</h2>
          </div>
          {bottlenecks.length === 0 ? <div className="analytics-c23">No bottleneck data</div> : (
            <div className="analytics-c28">
              {bottlenecks.map((b, i) => (
                <div key={b.activityName} className="analytics-c29">
                  <div className="analytics-c30" style={{ background: COLORS[i % COLORS.length] }}>
                    {i + 1}
                  </div>
                  <div className="analytics-c31">
                    <div className="analytics-c32">
                      <span className="analytics-c33">{b.activityName}</span>
                      <span className="analytics-c34">{fmtMin(Math.round(b.medianMinutes))} avg</span>
                    </div>
                    <div className="analytics-c35">
                      <div className="analytics-c36"
                        style={{ width: `${Math.min(100, (b.medianMinutes / (bottlenecks[0]?.medianMinutes || 1)) * 100)}%`, background: COLORS[i % COLORS.length] }} />
                    </div>
                    <div className="analytics-c37">
                      <span>{b.entryCount} entries</span>
                      <span>Max: {fmtMin(b.maxMinutes)}</span>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      )}

      {/* High-Effort Orders Detail – always visible */}
      <div className="analytics-c38">
        <div className="analytics-c39">
          <h2 className="analytics-c22">High-Effort Orders Detail</h2>
        </div>
        <table className="analytics-c40">
          <thead>
            <tr className="analytics-c41">
              {['Rank', 'Order #', 'Client', 'Agent', 'Region', 'Visit Type', 'Hours', 'Entries', 'Status'].map(h => (
                <th key={h} className="analytics-c42">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {effortOrders.map((o, i) => (
              <tr key={o.orderID} className="analytics-c43">
                <td className="analytics-c44">#{i + 1}</td>
                <td className="analytics-c45">{o.orderNumber}</td>
                <td className="analytics-c46">{o.clientName}</td>
                <td className="analytics-c47">{o.agentName}</td>
                <td className="analytics-c48">{o.region || '-'}</td>
                <td className="analytics-c48">{o.visitType != null ? VISIT_TYPE_LABEL[o.visitType as keyof typeof VISIT_TYPE_LABEL] : '-'}</td>
                <td className="analytics-c49">{(o.totalMinutes / 60).toFixed(1)}h</td>
                <td className="analytics-c50">{o.entryCount}</td>
                <td className="analytics-c51"><span className="analytics-c52">{o.status}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      </div>{/* end analytics-content-loading wrapper */}
      </div>

      {isAiOpen && (
        <aside id="analytics-ai-panel" className="analytics-ai-panel" aria-label="AI Assistant">
          <div className="analytics-ai-panel__header">
            <div className="analytics-ai-panel__title-wrap">
              <Sparkles size={16} className="analytics-ai-panel__sparkle" />
              <div>
                <h3 className="analytics-ai-panel__title">AI Assistant</h3>
                <p className="analytics-ai-panel__subtitle">Your analytics copilot</p>
              </div>
            </div>
            <button className="analytics-ai-panel__close" onClick={() => setIsAiOpen(false)} aria-label="Close AI panel">
              <X size={16} />
            </button>
          </div>

          <div className="analytics-ai-context">
            <div className="analytics-ai-context__range">
              {filter.fromDate || 'All time'} {filter.toDate ? `to ${filter.toDate}` : ''} | {filter.region || 'All Regions'}
            </div>
          </div>

          <div className="analytics-ai-insights">
            <h4 className="analytics-ai-section-title">Key Insights</h4>
            <div className="analytics-ai-insight-card analytics-ai-insight-card--hold">
              <span className="analytics-ai-insight-dot" />
              <div>
                <div className="analytics-ai-insight-title">On-hold orders</div>
                <div className="analytics-ai-insight-text">
                  {keyInsights.holdShare !== null
                    ? `${keyInsights.holdShare}% of orders are currently on hold.`
                    : 'No order volume yet.'}
                </div>
              </div>
            </div>
            <div className="analytics-ai-insight-card analytics-ai-insight-card--activity">
              <span className="analytics-ai-insight-dot" />
              <div>
                <div className="analytics-ai-insight-title">Longest activity</div>
                <div className="analytics-ai-insight-text">
                  {keyInsights.topActivity
                    ? `${keyInsights.topActivity.activityName} is taking the highest time (${fmtMin(keyInsights.topActivity.totalMinutes)}).`
                    : 'No activity data loaded.'}
                </div>
              </div>
            </div>
            <div className="analytics-ai-insight-card analytics-ai-insight-card--agent">
              <span className="analytics-ai-insight-dot" />
              <div>
                <div className="analytics-ai-insight-title">Top agent by effort</div>
                <div className="analytics-ai-insight-text">
                  {keyInsights.topAgent
                    ? `${keyInsights.topAgent.agentName} has the highest logged time (${fmtMin(keyInsights.topAgent.totalMinutes)}).`
                    : 'No agent data loaded.'}
                </div>
              </div>
            </div>
          </div>

          <div className="analytics-ai-suggested">
            <h4 className="analytics-ai-section-title">Suggested questions</h4>
            <div className="analytics-ai-suggested-list">
              {SUGGESTED_QUESTIONS.map((question) => (
                <button
                  key={question}
                  className="analytics-ai-suggested-btn"
                  onClick={() => submitAiQuestion(question)}
                  disabled={aiLoading}
                >
                  {question}
                </button>
              ))}
            </div>
          </div>

          <div className="analytics-ai-chat">
            {aiMessages.length === 0 ? (
              <div className="analytics-ai-empty">Ask anything about your analytics data.</div>
            ) : (
              aiMessages.map((message) => (
                <div
                  key={message.id}
                  className={`analytics-ai-message ${message.role === 'user' ? 'analytics-ai-message--user' : 'analytics-ai-message--assistant'}`}
                >
                  <div className="analytics-ai-message__icon">
                    {message.role === 'user' ? <User size={14} /> : <Bot size={14} />}
                  </div>
                  <div className="analytics-ai-message__content">
                    <p>{message.text}</p>
                    {message.meta && <span className="analytics-ai-message__meta">{message.meta}</span>}
                    {message.payload?.sql && (
                      <details className="analytics-ai-message__sql">
                        <summary>View SQL</summary>
                        <pre>{message.payload.sql}</pre>
                      </details>
                    )}
                  </div>
                </div>
              ))
            )}
          </div>

          <form
            className="analytics-ai-input"
            onSubmit={(e) => {
              e.preventDefault();
              submitAiQuestion(askInput);
            }}
          >
            <input
              value={askInput}
              onChange={(e) => setAskInput(e.target.value)}
              placeholder="Ask anything about your data..."
              className="analytics-ai-input__field"
              disabled={aiLoading}
            />
            <button
              type="submit"
              className="analytics-ai-input__send"
              disabled={aiLoading || !askInput.trim()}
              aria-label="Send question"
            >
              {aiLoading ? <Loader2 size={15} className="analytics-ai-spin" /> : <Send size={15} />}
            </button>
          </form>
        </aside>
      )}
    </div>
  );
}
