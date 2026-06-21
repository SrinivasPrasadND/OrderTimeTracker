import { useState, useEffect, useCallback, useRef } from 'react';
import { timeEntriesApi, ordersApi, subActivitiesApi } from '../services/api';
import type { Activity, SubActivity, TimeEntry, Order, TimerSession } from '../types';
import { Play, Pause, Square, Plus, Pencil, Trash2, ChevronLeft, ChevronRight, ChevronDown, X, Search } from 'lucide-react';
import { format, addDays, startOfWeek } from 'date-fns';
import { toast } from 'sonner';
import TimePicker from '../components/common/TimePicker';
import './TimeEntry.css';

const fmtMin = (m: number) => {
  const h = Math.floor(m / 60);
  const min = m % 60;
  if (h === 0) return `${min} min`;
  if (min === 0) return `${h}h`;
  return `${h}h ${min}m`;
};

export default function TimeEntryPage() {
  const [activities, setActivities] = useState<Activity[]>([]);
  const [subActivities, setSubActivities] = useState<SubActivity[]>([]);
  const [orders, setOrders] = useState<Order[]>([]);
  const [entries, setEntries] = useState<TimeEntry[]>([]);
  const [timers, setTimers] = useState<TimerSession[]>([]);
  const [elapsedMap, setElapsedMap] = useState<Record<number, number>>({});
  const [weekStart, setWeekStart] = useState(() => startOfWeek(new Date(), { weekStartsOn: 1 }));
  const [loading, setLoading] = useState(true);

  // Form state
  const [showForm, setShowForm] = useState(false);
  const [editEntry, setEditEntry] = useState<TimeEntry | null>(null);
  const [form, setForm] = useState({ orderID: 0, activityID: 0, subActivityID: 0, workDescription: '', entryDate: format(new Date(), 'yyyy-MM-dd'), startTime: '', stopTime: '', durationMinutes: '', notes: '', editReason: '' });
  const [formErrors, setFormErrors] = useState<Record<string, string>>({});
  const [deleteConfirm, setDeleteConfirm] = useState<TimeEntry | null>(null);

  // Timer form
  const [timerOrderID, setTimerOrderID] = useState(0);
  const [timerActivityID, setTimerActivityID] = useState(0);
  const [timerSubActivityID, setTimerSubActivityID] = useState(0);
  const [stopTarget, setStopTarget] = useState<{ sessionId: number; notes: string } | null>(null);

  // Local epoch tracking — ensures each timer always starts from 00:00:00
  const localEpochMap = useRef<Record<number, number>>({});
  const frozenElapsedRef = useRef<Record<number, number>>({});

  const loadData = useCallback(async () => {
    setLoading(true);
    try {
      const ws = format(weekStart, 'yyyy-MM-dd');
      const [actRes, ordRes, entrRes, timRes, subActRes] = await Promise.all([
        timeEntriesApi.getActivities(),
        ordersApi.getMyOrders(),
        timeEntriesApi.getWeekly(ws),
        timeEntriesApi.getActiveTimers(),
        subActivitiesApi.getActive(),
      ]);
      setActivities(actRes.data);
      setSubActivities(subActRes.data);
      setOrders(ordRes.data);
      setEntries(entrRes.data.entries || []);
      const loadedTimers: TimerSession[] = timRes.data ?? [];
      setTimers(loadedTimers);
      // Initialise local epoch for any timer not yet tracked (page load / reload)
      const now = Date.now();
      // Server returns UTC datetimes without 'Z'; append it so JS parses them as UTC
      const toUtcMs = (s: string) => new Date(s.endsWith('Z') || s.includes('+') ? s : s + 'Z').getTime();
      loadedTimers.forEach(t => {
        if (!(t.sessionID in localEpochMap.current)) {
          if (t.status === 'Running') {
            // Restore real elapsed so the clock continues from where it left off
            const serverElapsed = Math.max(0,
              Math.floor((now - toUtcMs(t.startedAt)) / 1000) - t.accumulatedPausedSeconds
            );
            localEpochMap.current[t.sessionID] = now - serverElapsed * 1000;
          } else if (t.status === 'Paused') {
            // Restore frozen elapsed from server data
            const frozen = t.pausedAt
              ? Math.max(0, Math.floor((toUtcMs(t.pausedAt) - toUtcMs(t.startedAt)) / 1000) - t.accumulatedPausedSeconds)
              : 0;
            frozenElapsedRef.current[t.sessionID] = frozen;
            localEpochMap.current[t.sessionID] = now; // placeholder, not used while paused
          }
        }
      });
    } finally { setLoading(false); }
  }, [weekStart]);

  useEffect(() => { loadData(); }, [loadData]);

  // Tick all running timers every second
  const timersRef = useRef<TimerSession[]>([]);
  useEffect(() => { timersRef.current = timers; }, [timers]);
  useEffect(() => {
    const interval = setInterval(() => {
      const now = Date.now();
      const updates: Record<number, number> = {};
      for (const t of timersRef.current) {
        if (t.status === 'Running') {
          const epoch = localEpochMap.current[t.sessionID] ?? now;
          updates[t.sessionID] = Math.max(0, Math.floor((now - epoch) / 1000));
        } else if (t.status === 'Paused') {
          updates[t.sessionID] = frozenElapsedRef.current[t.sessionID] ?? 0;
        }
      }
      setElapsedMap(updates);
    }, 1000);
    return () => clearInterval(interval);
  }, []);

  const fmtElapsed = (s: number) => `${String(Math.floor(s / 3600)).padStart(2, '0')}:${String(Math.floor((s % 3600) / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;

  const dayHeaderClass = (isToday: boolean) =>
    `timeentry-day-header ${isToday ? 'timeentry-day-header--today' : 'timeentry-day-header--normal'}`;
  const dayNumberClass = (isToday: boolean) =>
    `timeentry-day-number ${isToday ? 'timeentry-day-number--today' : ''}`;
  const timerCardClass = (isRunning: boolean) =>
    `timeentry-timer-card ${isRunning ? 'timeentry-timer-card--running' : 'timeentry-timer-card--paused'}`;
  const timerDotClass = (isRunning: boolean) =>
    `timeentry-timer-dot ${isRunning ? 'timeentry-timer-dot--running' : 'timeentry-timer-dot--paused'}`;
  const timerStateClass = (isRunning: boolean) =>
    `timeentry-timer-state ${isRunning ? 'timeentry-timer-state--running' : 'timeentry-timer-state--paused'}`;
  const timerElapsedClass = (isRunning: boolean) =>
    `timeentry-timer-elapsed ${isRunning ? 'timeentry-timer-elapsed--running' : 'timeentry-timer-elapsed--paused'}`;
  const pageNumberClass = (isActive: boolean) =>
    `timeentry-page-btn ${isActive ? 'timeentry-page-btn--active' : 'timeentry-page-btn--inactive'}`;
  const formInputClass = (hasError: boolean) =>
    `input ${hasError ? 'timeentry-input--error' : ''}`;
  const formTextareaClass = (hasError: boolean) =>
    `input timeentry-edit-reason ${hasError ? 'timeentry-input--error' : ''}`;

  const calcDuration = (start: string, stop: string): string => {
    if (!start || !stop) return '';
    const [sh, sm] = start.split(':').map(Number);
    const [eh, em] = stop.split(':').map(Number);
    const mins = (eh * 60 + em) - (sh * 60 + sm);
    return mins > 0 ? String(mins) : '';
  };

  const handleStart = async () => {
    if (!timerOrderID || !timerActivityID) return;
    const session = (await timeEntriesApi.startTimer({ orderID: timerOrderID, activityID: timerActivityID, subActivityID: timerSubActivityID || undefined })).data;
    localEpochMap.current[session.sessionID] = Date.now();
    setTimers(prev => [...prev, session]);
    setTimerOrderID(0); setTimerActivityID(0); setTimerSubActivityID(0);
  };

  const handlePause = async (sessionId: number) => {
    const frozen = elapsedMap[sessionId] ?? 0;
    const session = (await timeEntriesApi.pauseTimer(sessionId)).data;
    frozenElapsedRef.current[sessionId] = frozen;
    setTimers(prev => prev.map(t => t.sessionID === sessionId ? session : t));
  };

  const handleResume = async (sessionId: number) => {
    const frozen = frozenElapsedRef.current[sessionId] ?? 0;
    const session = (await timeEntriesApi.resumeTimer(sessionId)).data;
    localEpochMap.current[sessionId] = Date.now() - frozen * 1000;
    setTimers(prev => prev.map(t => t.sessionID === sessionId ? session : t));
  };

  const handleStop = async (sessionId: number, notes?: string) => {
    await timeEntriesApi.stopTimer(sessionId, { notes });
    delete localEpochMap.current[sessionId];
    delete frozenElapsedRef.current[sessionId];
    setTimers(prev => prev.filter(t => t.sessionID !== sessionId));
    setStopTarget(null);
    loadData();
  };

  const handleDiscard = async (sessionId: number) => {
    await timeEntriesApi.discardTimer(sessionId);
    delete localEpochMap.current[sessionId];
    delete frozenElapsedRef.current[sessionId];
    setTimers(prev => prev.filter(t => t.sessionID !== sessionId));
  };

  const handleDeleteConfirmed = async () => {
    if (!deleteConfirm) return;
    try {
      await timeEntriesApi.delete(deleteConfirm.entryID);
      toast.success('Entry deleted successfully');
    } catch {
      toast.error('Failed to delete entry');
    } finally {
      setDeleteConfirm(null);
      loadData();
    }
  };

  const validateForm = (): boolean => {
    const errs: Record<string, string> = {};
    if (!form.orderID) errs.orderID = 'Order is required';
    if (!form.activityID) errs.activityID = 'Activity is required';
    if (!form.entryDate) errs.entryDate = 'Date is required';
    if (!form.startTime) errs.startTime = 'Start time is required';
    if (!form.stopTime) errs.stopTime = 'End time is required';
    if (form.startTime && form.stopTime) {
      const startMins = +form.startTime.split(':')[0] * 60 + +form.startTime.split(':')[1];
      const endMins   = +form.stopTime.split(':')[0]  * 60 + +form.stopTime.split(':')[1];
      if (endMins - startMins < 1) errs.stopTime = 'End time must be at least 1 minute after start time';
    }
    if (editEntry && !form.editReason.trim()) errs.editReason = 'Edit reason is required';
    setFormErrors(errs);
    return Object.keys(errs).length === 0;
  };

  const handleSaveEntry = async () => {
    if (!validateForm()) return;
    const payload = {
      orderID: form.orderID, activityID: form.activityID,
      subActivityID: form.subActivityID || undefined,
      workDescription: form.workDescription || undefined,
      entryDate: form.entryDate,
      startTime: form.entryDate + 'T' + form.startTime + ':00',
      stopTime: form.stopTime ? form.entryDate + 'T' + form.stopTime + ':00' : undefined,
      durationMinutes: form.durationMinutes ? parseInt(form.durationMinutes) : undefined,
      notes: form.notes || undefined,
    };
    if (editEntry) {
      try {
        await timeEntriesApi.update(editEntry.entryID, { ...payload, editReason: form.editReason });
        toast.success('Entry updated successfully');
      } catch {
        toast.error('Failed to update entry');
        return;
      }
    } else {
      try {
        await timeEntriesApi.create(payload);
        toast.success('Entry created successfully');
      } catch {
        toast.error('Failed to create entry');
        return;
      }
    }
    setShowForm(false); setEditEntry(null);
    loadData();
  };

  const selectableOrders = orders.filter(o => (o.status || '').trim().toLowerCase() !== 'completed');

  // Tooltip
  const [tooltip, setTooltip] = useState<{ entry: TimeEntry; x: number; y: number } | null>(null);

  // Accordion
  const [entriesOpen, setEntriesOpen] = useState(true);
  const [entrySearch, setEntrySearch] = useState('');

  // Filter out auto-generated "Hold" activity entries from display
  const visibleEntries = entries.filter(e => e.activityName !== 'Hold');

  const filteredEntries = entrySearch.trim()
    ? visibleEntries.filter(e =>
        e.orderNumber.toLowerCase().includes(entrySearch.toLowerCase()) ||
        (e.clientName ?? '').toLowerCase().includes(entrySearch.toLowerCase()) ||
        e.activityName.toLowerCase().includes(entrySearch.toLowerCase())
      )
    : visibleEntries;

  // Pagination
  const [page, setPage] = useState(1);
  const PAGE_SIZE = 10;
  useEffect(() => { setPage(1); }, [weekStart]);
  useEffect(() => { setPage(1); }, [entrySearch]);
  const totalPages = Math.max(1, Math.ceil(filteredEntries.length / PAGE_SIZE));
  const pagedEntries = filteredEntries.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);

  // Week days
  const weekDays = Array.from({ length: 7 }, (_, i) => addDays(weekStart, i));
  const totalWeekMins = visibleEntries.reduce((s, e) => s + (e.durationMinutes || 0), 0);

  return (
    <div className="timeentry-c1">
      <div className="timeentry-c2">
        <div>
          <h1 className="timeentry-c3">Time Entry</h1>
          <p className="timeentry-c4">Log and track time spent on orders</p>
        </div>
        <button onClick={() => { setEditEntry(null); setForm({ orderID: 0, activityID: 0, subActivityID: 0, workDescription: '', entryDate: format(new Date(), 'yyyy-MM-dd'), startTime: format(new Date(), 'HH:mm'), stopTime: format(new Date(), 'HH:mm'), durationMinutes: '', notes: '', editReason: '' }); setFormErrors({}); setShowForm(true); }}
          className="timeentry-c5">
          <Plus size={16} /> Manual Entry
        </button>
      </div>

      <div className="timeentry-c6">
        {/* Timer Panel */}
        <div className="timeentry-c7">
          <div className="timeentry-c8">
            <h2 className="timeentry-c9">Start New Timer</h2>
            <div className="timeentry-c10">
              <div>
                <label className="timeentry-c11">Order <span className="req">*</span></label>
                <select value={timerOrderID} onChange={e => setTimerOrderID(+e.target.value)} className="timeentry-c12">
                  <option value={0}>Select order…</option>
                  {selectableOrders.map(o => <option key={o.orderID} value={o.orderID}>{o.orderNumber} – {o.clientName}</option>)}
                </select>
              </div>
              <div>
                <label className="timeentry-c11">Activity <span className="req">*</span></label>
                <select value={timerActivityID} onChange={e => { setTimerActivityID(+e.target.value); setTimerSubActivityID(0); }} className="timeentry-c12">
                  <option value={0}>Select activity…</option>
                  {activities.map(a => <option key={a.activityID} value={a.activityID}>{a.name}</option>)}
                </select>
              </div>
              {subActivities.length > 0 && (
                <div>
                  <label className="timeentry-c11">Sub-Activity</label>
                  <select value={timerSubActivityID} onChange={e => setTimerSubActivityID(+e.target.value)} className="timeentry-c12">
                    <option value={0}>Select sub-activity…</option>
                    {subActivities.map(s => <option key={s.subActivityID} value={s.subActivityID}>{s.name}</option>)}
                  </select>
                </div>
              )}
              <button onClick={handleStart} disabled={!timerOrderID || !timerActivityID}
                className="timeentry-c13">
                <Play size={16} /> Start Timer
              </button>
            </div>
          </div>
        </div>

        {/* Weekly View */}
        <div className="timeentry-c14">
          <div className="timeentry-c15">
            {/* Week navigator */}
            <div className="timeentry-c16">
              <button onClick={() => setWeekStart(d => addDays(d, -7))} className="timeentry-c17"><ChevronLeft size={16} /></button>
              <div className="timeentry-c18">
                {format(weekStart, 'MMM d')} – {format(addDays(weekStart, 6), 'MMM d, yyyy')}
                <span className="timeentry-c19">Total: <span className="timeentry-c20">{fmtMin(totalWeekMins)}</span></span>
              </div>
              <button onClick={() => setWeekStart(d => addDays(d, 7))} className="timeentry-c17"><ChevronRight size={16} /></button>
            </div>

            {/* Day columns */}
            <div>
              <table className="timeentry-c21">
                <thead>
                  <tr className="timeentry-c22">
                    {weekDays.map(d => {
                      const isToday = format(d, 'yyyy-MM-dd') === format(new Date(), 'yyyy-MM-dd');
                      const dayMins = filteredEntries.filter(e => e.entryDate.slice(0, 10) === format(d, 'yyyy-MM-dd')).reduce((s, e) => s + (e.durationMinutes || 0), 0);
                      return (
                        <th key={d.toISOString()} className={dayHeaderClass(isToday)}>
                          <div>{format(d, 'EEE')}</div>
                          <div className={dayNumberClass(isToday)}>{format(d, 'd')}</div>
                          {dayMins > 0 && <div className="timeentry-c20">{fmtMin(dayMins)}</div>}
                        </th>
                      );
                    })}
                  </tr>
                </thead>
                <tbody>
                  <tr>
                    {weekDays.map(d => {
                      const dayEntries = filteredEntries.filter(e => e.entryDate.slice(0, 10) === format(d, 'yyyy-MM-dd'));
                      return (
                        <td key={d.toISOString()} className="timeentry-c23">
                          <div className="timeentry-c24">
                            {dayEntries.map(e => (
                              <div
                                key={e.entryID}
                                className="timeentry-c25"
                                onMouseEnter={ev => { const r = ev.currentTarget.getBoundingClientRect(); setTooltip({ entry: e, x: Math.min(r.left, window.innerWidth - 224), y: r.top }); }}
                                onMouseLeave={() => setTooltip(null)}
                              >
                                <div className="timeentry-c26">{e.orderNumber}</div>
                                <div className="timeentry-c27">{e.activityName}</div>
                                <div className="timeentry-c20">{e.durationMinutes != null ? fmtMin(e.durationMinutes) : '—'}</div>
                                <div className="timeentry-c28">
                                  <button onClick={() => {
                                    setEditEntry(e);
                                    setForm({ orderID: e.orderID, activityID: e.activityID, subActivityID: e.subActivityID || 0, workDescription: e.workDescription || '', entryDate: e.entryDate.slice(0, 10), startTime: e.startTime ? format(new Date(e.startTime), 'HH:mm') : '', stopTime: e.stopTime ? format(new Date(e.stopTime), 'HH:mm') : '', durationMinutes: String(e.durationMinutes || ''), notes: e.notes || '', editReason: '' });
                                    setFormErrors({}); setShowForm(true);
                                  }} className="timeentry-c29"><Pencil size={10} /></button>
                                  <button onClick={() => setDeleteConfirm(e)} className="timeentry-c30"><Trash2 size={10} /></button>
                                </div>
                              </div>
                            ))}
                          </div>
                        </td>
                      );
                    })}
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

        </div>
      </div>

      {/* Active Timer Cards — full width */}
      {timers.length > 0 && (
        <div className="timeentry-c31">
          {timers.map(t => {
            const secs = elapsedMap[t.sessionID] ?? 0;
            const isRunning = t.status === 'Running';
            return (
              <div key={t.sessionID} className={timerCardClass(isRunning)}>
                <div className={timerDotClass(isRunning)} />
                <div className="timeentry-c32">
                  <div className="timeentry-c33">
                    <span className="timeentry-c34">{t.orderNumber}</span>
                    <span className="timeentry-c35">·</span>
                    <span className="timeentry-c36">{t.activityName}</span>
                    {t.subActivityName && (
                      <><span className="timeentry-c35">›</span><span className="timeentry-c37">{t.subActivityName}</span></>
                    )}
                  </div>
                  <div className={timerStateClass(isRunning)}>
                    {isRunning ? '● Running' : '⏸ Paused'}
                  </div>
                </div>
                <div className={timerElapsedClass(isRunning)}>
                  {fmtElapsed(secs)}
                </div>
                <div className="timeentry-c38">
                  {isRunning ? (
                    <button onClick={() => handlePause(t.sessionID)}
                      className="timeentry-c39">
                      <Pause size={13} /> Pause
                    </button>
                  ) : (
                    <button onClick={() => handleResume(t.sessionID)}
                      className="timeentry-c40">
                      <Play size={13} /> Resume
                    </button>
                  )}
                  <button onClick={() => setStopTarget({ sessionId: t.sessionID, notes: '' })}
                    className="timeentry-c41">
                    <Square size={13} /> Stop
                  </button>
                  <button onClick={() => handleDiscard(t.sessionID)}
                    title="Discard timer"
                    className="timeentry-c42">
                    <X size={15} />
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Entries search */}
      <div className="timeentry-c43">
        <div className="timeentry-c44">
          <Search size={14} className="timeentry-c45" />
          <input
            value={entrySearch}
            onChange={e => setEntrySearch(e.target.value)}
            placeholder="Search by order, client, activity…"
            className="timeentry-c46"
          />
          {entrySearch && (
            <button onClick={() => setEntrySearch('')} className="timeentry-c47">
              <X size={14} />
            </button>
          )}
        </div>
      </div>

      {/* Entries list — full width */}
      <div className="timeentry-c48">
        <button
          onClick={() => setEntriesOpen(o => !o)}
          className="timeentry-c49"
        >
          <span className="timeentry-c50">This Week's Entries</span>
          <ChevronDown size={18} className={`timeentry-chevron ${entriesOpen ? 'timeentry-chevron--open' : ''}`} />
        </button>
        {entriesOpen && <>
        {/* Header */}
        <div className="timeentry-c51">
          <div className="timeentry-c52">Order / Date</div>
          <div className="timeentry-c53">Activity</div>
          <div className="timeentry-c54">Client</div>
          <div className="timeentry-c54">Description</div>
          <div className="timeentry-c55">Time Spent</div>
          <div className="timeentry-c56"></div>
        </div>
        <div className="timeentry-c57">
          {loading ? <div className="timeentry-c58">Loading…</div>
           : visibleEntries.length === 0 ? <div className="timeentry-c58">No entries this week</div>
           : filteredEntries.length === 0 ? <div className="timeentry-c58">No entries match your search</div>
           : pagedEntries.map(e => (
            <div key={e.entryID} className="timeentry-c59">
              <div className="timeentry-c52">
                <div className="timeentry-c60">{e.orderNumber}</div>
                <div className="timeentry-c61">{format(new Date(e.entryDate), 'dd MMM yyyy')}</div>
              </div>
              <div className="timeentry-c53">
                <div className="timeentry-c62">{e.activityName}</div>
                {e.subActivityName && <div className="timeentry-c63">› {e.subActivityName}</div>}
              </div>
              <div className="timeentry-c54">
                {e.clientName
                  ? <span className="timeentry-c64">{e.clientName}</span>
                  : <span className="timeentry-c65">—</span>}
              </div>
              <div className="timeentry-c54">
                {e.workDescription
                  ? <span className="timeentry-c64">{e.workDescription}</span>
                  : <span className="timeentry-c65">—</span>}
              </div>
              <div className="timeentry-c55">
                {e.durationMinutes != null
                  ? <span className="timeentry-c66">{fmtMin(e.durationMinutes)}</span>
                  : <span className="timeentry-c65">—</span>}
              </div>
              <div className="timeentry-c67">
                <button onClick={() => { setEditEntry(e); setForm({ orderID: e.orderID, activityID: e.activityID, subActivityID: e.subActivityID || 0, workDescription: e.workDescription || '', entryDate: e.entryDate.slice(0, 10), startTime: e.startTime ? format(new Date(e.startTime), 'HH:mm') : '', stopTime: e.stopTime ? format(new Date(e.stopTime), 'HH:mm') : '', durationMinutes: String(e.durationMinutes || ''), notes: e.notes || '', editReason: '' }); setFormErrors({}); setShowForm(true); }} className="timeentry-c68"><Pencil size={13} /></button>
                <button onClick={() => setDeleteConfirm(e)} className="timeentry-c69"><Trash2 size={13} /></button>
              </div>
            </div>
          ))}
        </div>
        {/* Pagination controls */}
        {!loading && filteredEntries.length > 0 && (
          <div className="timeentry-c70">
            <span className="timeentry-c71">
              Showing {(page - 1) * PAGE_SIZE + 1}–{Math.min(page * PAGE_SIZE, filteredEntries.length)} of {filteredEntries.length} entries
            </span>
            <div className="timeentry-c72">
              <button
                onClick={() => setPage(p => Math.max(1, p - 1))}
                disabled={page === 1}
                className="timeentry-c73">
                ← Prev
              </button>
              {Array.from({ length: totalPages }, (_, i) => i + 1).map(n => (
                <button
                  key={n}
                  onClick={() => setPage(n)}
                  className={pageNumberClass(n === page)}>
                  {n}
                </button>
              ))}
              <button
                onClick={() => setPage(p => Math.min(totalPages, p + 1))}
                disabled={page === totalPages}
                className="timeentry-c73">
                Next →
              </button>
            </div>
          </div>
        )}
        </>}
      </div>

      {/* Fixed entry tooltip — escapes overflow clipping */}
      {tooltip && (
        <div
          className="timeentry-c74"
          style={{ left: tooltip.x, top: tooltip.y - 10, transform: 'translateY(-100%)' }}
        >
          <div className="timeentry-c75">{tooltip.entry.orderNumber}</div>
          <div className="timeentry-c76"><b>{tooltip.entry.clientName}</b></div>
          <div className="timeentry-c76">{tooltip.entry.activityName}</div>
          {tooltip.entry.subActivityName && <div className="timeentry-c77">› {tooltip.entry.subActivityName}</div>}
          {tooltip.entry.durationMinutes != null && (
            <div className="timeentry-c78">{fmtMin(tooltip.entry.durationMinutes)}</div>
          )}
          {tooltip.entry.notes && (
            <div className="timeentry-c79">{tooltip.entry.notes}</div>
          )}
          <div className="timeentry-c80" />
        </div>
      )}

      {/* Manual Entry Modal */}
      {showForm && (
        <div className="timeentry-c81">
          <div className="timeentry-c82">
            <div className="timeentry-c83">
              <h2 className="timeentry-c84">{editEntry ? 'Edit Entry' : 'Manual Time Entry'}</h2>
              <button onClick={() => { setShowForm(false); setFormErrors({}); }}><X size={20} className="timeentry-c77" /></button>
            </div>
            <div className="timeentry-c85">
              <div>
                <label className="timeentry-c11">Order <span className="req">*</span></label>
                <select
                  value={form.orderID}
                  onChange={e => { setForm(f => ({ ...f, orderID: +e.target.value })); setFormErrors(fe => ({ ...fe, orderID: '' })); }}
                  className={formInputClass(!!formErrors.orderID)}
                >
                  <option value={0}>Select order…</option>
                  {selectableOrders.map(o => <option key={o.orderID} value={o.orderID}>{o.orderNumber} – {o.clientName}</option>)}
                </select>
                {formErrors.orderID && <p className="timeentry-c86">{formErrors.orderID}</p>}
              </div>
              <div className="timeentry-c87">
                <div>
                  <label className="timeentry-c11">Activity <span className="req">*</span></label>
                  <select
                    value={form.activityID}
                    onChange={e => { setForm(f => ({ ...f, activityID: +e.target.value, subActivityID: 0 })); setFormErrors(fe => ({ ...fe, activityID: '' })); }}
                    className={formInputClass(!!formErrors.activityID)}
                  >
                    <option value={0}>Select…</option>
                    {activities.map(a => <option key={a.activityID} value={a.activityID}>{a.name}</option>)}
                  </select>
                  {formErrors.activityID && <p className="timeentry-c86">{formErrors.activityID}</p>}
                </div>
                <div>
                  <label className="timeentry-c11">Sub-Activity</label>
                  <select value={form.subActivityID} onChange={e => setForm(f => ({ ...f, subActivityID: +e.target.value }))} className="timeentry-c12">
                    <option value={0}>None</option>
                    {subActivities.map(s => <option key={s.subActivityID} value={s.subActivityID}>{s.name}</option>)}
                  </select>
                </div>
              </div>
              <div>
                <label className="timeentry-c11">Date <span className="req">*</span></label>
                <input
                  type="date"
                  value={form.entryDate}
                  onChange={e => { setForm(f => ({ ...f, entryDate: e.target.value })); setFormErrors(fe => ({ ...fe, entryDate: '' })); }}
                  className={formInputClass(!!formErrors.entryDate)}
                />
                {formErrors.entryDate && <p className="timeentry-c86">{formErrors.entryDate}</p>}
              </div>
              <div className="timeentry-c88">
                <div className="timeentry-tp-row">
                  <div className="timeentry-tp-cell">
                    <label className="timeentry-c11">Start Time <span className="req">*</span></label>
                    <TimePicker
                      value={form.startTime}
                      onChange={newStart => {
                        setForm(f => ({ ...f, startTime: newStart, durationMinutes: calcDuration(newStart, f.stopTime) }));
                        setFormErrors(fe => ({ ...fe, startTime: '', stopTime: '' }));
                      }}
                    />
                    {formErrors.startTime && <p className="timeentry-c86">{formErrors.startTime}</p>}
                  </div>
                  <div className="timeentry-tp-cell">
                    <label className="timeentry-c11">Stop Time <span className="req">*</span></label>
                    <TimePicker
                      value={form.stopTime}
                      onChange={newStop => {
                        setForm(f => ({ ...f, stopTime: newStop, durationMinutes: calcDuration(f.startTime, newStop) }));
                        setFormErrors(fe => ({ ...fe, stopTime: '' }));
                      }}
                    />
                    {formErrors.stopTime && <p className="timeentry-c86">{formErrors.stopTime}</p>}
                  </div>
                </div>
                <div className="timeentry-dur-row">
                  <label className="timeentry-c11">Duration</label>
                  <input type="number" value={form.durationMinutes} readOnly className="timeentry-c90" placeholder="Auto" />
                  <span className="timeentry-dur-unit">min</span>
                </div>
              </div>
              <div>
                <label className="timeentry-c11">Description</label>
                <textarea rows={4} value={form.workDescription} onChange={e => setForm(f => ({ ...f, workDescription: e.target.value }))} className="timeentry-c91" />
              </div>
              {editEntry && (
                <div>
                  <label className="timeentry-c11">Edit Reason <span className="req">*</span></label>
                  <textarea
                    rows={2}
                    value={form.editReason}
                    onChange={e => { setForm(f => ({ ...f, editReason: e.target.value })); setFormErrors(fe => ({ ...fe, editReason: '' })); }}
                    className={formTextareaClass(!!formErrors.editReason)}
                    placeholder="Reason for editing this entry"
                  />
                  {formErrors.editReason && <p className="timeentry-c86">{formErrors.editReason}</p>}
                </div>
              )}
            </div>
            <div className="timeentry-c92">
              <button onClick={() => { setShowForm(false); setFormErrors({}); }} className="timeentry-c93">Cancel</button>
              <button onClick={handleSaveEntry} className="timeentry-c94">Save Entry</button>
            </div>
          </div>
        </div>
      )}

      {/* Delete Confirmation Modal */}
      {deleteConfirm && (
        <div className="timeentry-c81">
          <div className="timeentry-c95">
            <div className="timeentry-c83">
              <h2 className="timeentry-c84">Confirm Delete</h2>
              <button onClick={() => setDeleteConfirm(null)}><X size={20} className="timeentry-c77" /></button>
            </div>
            <div className="timeentry-c96">
              <p className="timeentry-c97">Are you sure you want to delete this time entry?</p>
              <div className="timeentry-c98">
                <div className="timeentry-c72">
                  <span className="timeentry-c99">Order</span>
                  <span className="timeentry-c100">{deleteConfirm.orderNumber}</span>
                </div>
                <div className="timeentry-c72">
                  <span className="timeentry-c99">Activity</span>
                  <span className="timeentry-c101">{deleteConfirm.activityName}</span>
                </div>
                {deleteConfirm.subActivityName && (
                  <div className="timeentry-c72">
                    <span className="timeentry-c99">Sub</span>
                    <span className="timeentry-c102">{deleteConfirm.subActivityName}</span>
                  </div>
                )}
                <div className="timeentry-c72">
                  <span className="timeentry-c99">Duration</span>
                  <span className="timeentry-c103">{deleteConfirm.durationMinutes != null ? fmtMin(deleteConfirm.durationMinutes) : '—'}</span>
                </div>
              </div>
            </div>
            <div className="timeentry-c92">
              <button onClick={() => setDeleteConfirm(null)} className="timeentry-c93">Cancel</button>
              <button onClick={handleDeleteConfirmed} className="timeentry-c104">Delete</button>
            </div>
          </div>
        </div>
      )}

      {/* Stop Modal */}
      {stopTarget && (
        <div className="timeentry-c105">
          <div className="timeentry-c106">
            <h3 className="timeentry-c107">Stop Timer & Save</h3>
            <label className="timeentry-c11">Notes (optional)</label>
            <textarea rows={3} value={stopTarget.notes} onChange={e => setStopTarget(s => s ? { ...s, notes: e.target.value } : s)} className="timeentry-c108" placeholder="Any notes about this work session" />
            <div className="timeentry-c109">
              <button onClick={() => setStopTarget(null)} className="timeentry-c110">Cancel</button>
              <button onClick={() => handleStop(stopTarget.sessionId, stopTarget.notes || undefined)} className="timeentry-c111">Stop & Save</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
