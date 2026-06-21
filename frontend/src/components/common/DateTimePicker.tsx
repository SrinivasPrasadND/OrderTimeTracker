import { useState, useRef, useCallback, useEffect } from 'react';
import {
  format,
  startOfMonth, endOfMonth,
  startOfWeek, endOfWeek,
  addMonths, subMonths,
  isSameDay, isSameMonth,
} from 'date-fns';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import './DateTimePicker.css';

interface Props {
  value: string; // "YYYY-MM-DDTHH:mm"
  onChange: (v: string) => void;
}

/* helpers */

function parseVal(value: string) {
  if (!value) {
    const now = new Date();
    return { date: now, hours: now.getHours(), minutes: now.getMinutes() };
  }
  const [datePart, timePart = '00:00'] = value.split('T');
  const [y, mo, d] = datePart.split('-').map(Number);
  const [h, min] = timePart.split(':').map(Number);
  return { date: new Date(y, mo - 1, d), hours: h, minutes: min };
}

function buildVal(date: Date, h: number, m: number): string {
  const y  = date.getFullYear();
  const mo = String(date.getMonth() + 1).padStart(2, '0');
  const d  = String(date.getDate()).padStart(2, '0');
  return `${y}-${mo}-${d}T${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

/* SVG clock geometry */
const CX = 100, CY = 100, R = 72;

function posAt(deg: number, r: number) {
  const rad = (deg - 90) * (Math.PI / 180);
  return { x: CX + r * Math.cos(rad), y: CY + r * Math.sin(rad) };
}

function angleFromPointer(svgEl: SVGSVGElement, clientX: number, clientY: number) {
  const rect = svgEl.getBoundingClientRect();
  const scaleX = 200 / rect.width;
  const scaleY = 200 / rect.height;
  const dx = (clientX - rect.left) * scaleX - CX;
  const dy = (clientY - rect.top)  * scaleY - CY;
  let deg = Math.atan2(dy, dx) * (180 / Math.PI) + 90;
  if (deg < 0) deg += 360;
  return deg;
}

const HOUR_LABELS = [12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
const TICK_LABELS = ['00','05','10','15','20','25','30','35','40','45','50','55'];
const DAY_NAMES   = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

/* component */

export default function DateTimePicker({ value, onChange }: Props) {
  const { date: selDate, hours: selH, minutes: selM } = parseVal(value);

  const [calMonth, setCalMonth] = useState(() => startOfMonth(parseVal(value).date));
  const [clockMode, setClockMode] = useState<'hour' | 'minute'>('hour');

  /* inline-edit state */
  const [editingHour,   setEditingHour]   = useState(false);
  const [editingMinute, setEditingMinute] = useState(false);
  const [editHourVal,   setEditHourVal]   = useState('');
  const [editMinVal,    setEditMinVal]    = useState('');

  const ampm: 'AM' | 'PM' = selH >= 12 ? 'PM' : 'AM';
  const h12 = selH === 0 ? 12 : selH > 12 ? selH - 12 : selH;

  /* calendar grid */
  const calStart = startOfWeek(startOfMonth(calMonth), { weekStartsOn: 1 });
  const calEnd   = endOfWeek(endOfMonth(calMonth), { weekStartsOn: 1 });
  const days: Date[] = [];
  let cur = calStart;
  while (cur <= calEnd) { days.push(new Date(cur)); cur = new Date(cur.getTime() + 86400000); }

  /* date/time handlers */
  const handleDateClick = (d: Date) => onChange(buildVal(d, selH, selM));

  const handleHourClick = (h: number) => {
    let h24 = h;
    if (ampm === 'PM' && h !== 12) h24 = h + 12;
    if (ampm === 'AM' && h === 12) h24 = 0;
    onChange(buildVal(selDate, h24, selM));
    setClockMode('minute');
  };

  const handleMinuteClick = (m: number) => onChange(buildVal(selDate, selH, m));

  const handleAmPm = (ap: 'AM' | 'PM') => {
    if (ap === ampm) return;
    let h24 = selH;
    if (ap === 'PM' && selH < 12) h24 = selH + 12;
    if (ap === 'AM' && selH >= 12) h24 = selH - 12;
    onChange(buildVal(selDate, h24, selM));
  };

  /* inline edit commit */
  const commitHour = (raw: string) => {
    setEditingHour(false);
    const n = parseInt(raw, 10);
    if (isNaN(n) || n < 1 || n > 12) return;
    let h24 = n;
    if (ampm === 'PM' && n !== 12) h24 = n + 12;
    if (ampm === 'AM' && n === 12) h24 = 0;
    onChange(buildVal(selDate, h24, selM));
  };

  const commitMinute = (raw: string) => {
    setEditingMinute(false);
    const n = parseInt(raw, 10);
    if (isNaN(n) || n < 0 || n > 59) return;
    onChange(buildVal(selDate, selH, n));
  };

  /* drag */
  const svgRef   = useRef<SVGSVGElement>(null);
  const dragging = useRef(false);

  const applyAngle = useCallback((deg: number) => {
    if (clockMode === 'hour') {
      let h = Math.round(deg / 30) % 12;
      if (h === 0) h = 12;
      // apply without auto-advancing to minute mode during drag
      let h24 = h;
      if (ampm === 'PM' && h !== 12) h24 = h + 12;
      if (ampm === 'AM' && h === 12) h24 = 0;
      onChange(buildVal(selDate, h24, selM));
    } else {
      let m = Math.round(deg / 6) % 60;
      if (m < 0) m += 60;
      onChange(buildVal(selDate, selH, m));
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [clockMode, ampm, selDate, selH, selM]);

  const onPointerMove = useCallback((e: PointerEvent) => {
    if (!dragging.current || !svgRef.current) return;
    applyAngle(angleFromPointer(svgRef.current, e.clientX, e.clientY));
  }, [applyAngle]);

  const onPointerUp = useCallback(() => { dragging.current = false; }, []);

  useEffect(() => {
    window.addEventListener('pointermove', onPointerMove);
    window.addEventListener('pointerup',   onPointerUp);
    return () => {
      window.removeEventListener('pointermove', onPointerMove);
      window.removeEventListener('pointerup',   onPointerUp);
    };
  }, [onPointerMove, onPointerUp]);

  const handleDialPointerDown = (e: React.PointerEvent<SVGSVGElement>) => {
    if ((e.target as Element).closest('.dtp-num-group')) return; // let click handlers work
    dragging.current = true;
    if (svgRef.current) applyAngle(angleFromPointer(svgRef.current, e.clientX, e.clientY));
  };

  /* SVG geometry */
  const hourAngle   = (h12 % 12) * 30;
  const minuteAngle = selM * 6;
  const handAngle   = clockMode === 'hour' ? hourAngle : minuteAngle;
  const handPos     = posAt(handAngle, R);

  return (
    <div className="dtp-root">
      <div className="dtp-panels">

        {/* Calendar */}
        <div className="dtp-calendar">
          <div className="dtp-cal-nav">
            <button onClick={() => setCalMonth(m => subMonths(m, 1))} className="dtp-nav-btn">
              <ChevronLeft size={13} />
            </button>
            <span className="dtp-cal-month">{format(calMonth, 'MMMM yyyy')}</span>
            <button onClick={() => setCalMonth(m => addMonths(m, 1))} className="dtp-nav-btn">
              <ChevronRight size={13} />
            </button>
          </div>

          <div className="dtp-cal-grid">
            {DAY_NAMES.map(n => <div key={n} className="dtp-cal-hdr">{n}</div>)}
            {days.map((d, i) => {
              const isSel   = isSameDay(d, selDate);
              const isOther = !isSameMonth(d, calMonth);
              const isToday = isSameDay(d, new Date());
              return (
                <button
                  key={i}
                  onClick={() => handleDateClick(d)}
                  className={[
                    'dtp-cal-day',
                    isSel   ? 'dtp-cal-day--sel'   : '',
                    isOther ? 'dtp-cal-day--other'  : '',
                    isToday && !isSel ? 'dtp-cal-day--today' : '',
                  ].filter(Boolean).join(' ')}
                >
                  {d.getDate()}
                </button>
              );
            })}
          </div>
        </div>

        {/* Clock */}
        <div className="dtp-clock">

          {/* Digital display — click to type */}
          <div className="dtp-clock-display">
            {editingHour ? (
              <input
                className="dtp-seg dtp-seg--edit"
                autoFocus
                value={editHourVal}
                onChange={e => setEditHourVal(e.target.value)}
                onBlur={() => commitHour(editHourVal)}
                onKeyDown={e => {
                  if (e.key === 'Enter') commitHour(editHourVal);
                  if (e.key === 'Escape') setEditingHour(false);
                }}
              />
            ) : (
              <button
                className={`dtp-seg ${clockMode === 'hour' ? 'dtp-seg--active' : ''}`}
                title="Click to type hour"
                onClick={() => { setClockMode('hour'); setEditingHour(true); setEditHourVal(String(h12)); }}
              >
                {String(h12).padStart(2, '0')}
              </button>
            )}
            <span className="dtp-seg-colon">:</span>
            {editingMinute ? (
              <input
                className="dtp-seg dtp-seg--edit"
                autoFocus
                value={editMinVal}
                onChange={e => setEditMinVal(e.target.value)}
                onBlur={() => commitMinute(editMinVal)}
                onKeyDown={e => {
                  if (e.key === 'Enter') commitMinute(editMinVal);
                  if (e.key === 'Escape') setEditingMinute(false);
                }}
              />
            ) : (
              <button
                className={`dtp-seg ${clockMode === 'minute' ? 'dtp-seg--active' : ''}`}
                title="Click to type minute"
                onClick={() => { setClockMode('minute'); setEditingMinute(true); setEditMinVal(String(selM).padStart(2, '0')); }}
              >
                {String(selM).padStart(2, '0')}
              </button>
            )}
            <div className="dtp-ampm">
              <button className={`dtp-ampm-btn ${ampm === 'AM' ? 'dtp-ampm-btn--active' : ''}`} onClick={() => handleAmPm('AM')}>AM</button>
              <button className={`dtp-ampm-btn ${ampm === 'PM' ? 'dtp-ampm-btn--active' : ''}`} onClick={() => handleAmPm('PM')}>PM</button>
            </div>
          </div>

          {/* SVG Dial */}
          <svg
            ref={svgRef}
            viewBox="0 0 200 200"
            className="dtp-dial"
            onPointerDown={handleDialPointerDown}
            style={{ touchAction: 'none', cursor: 'crosshair' }}
          >
            {/* track ring */}
            <circle cx={CX} cy={CY} r={R + 18} className="dtp-dial-track" />

            {/* minute ticks — 60 thin lines around the ring */}
            {clockMode === 'minute' && Array.from({ length: 60 }, (_, i) => {
              const p1 = posAt(i * 6, R + 10);
              const p2 = posAt(i * 6, R + 17);
              const isFive = i % 5 === 0;
              return (
                <line key={i}
                  x1={p1.x} y1={p1.y} x2={p2.x} y2={p2.y}
                  stroke={isFive ? '#94a3b8' : '#cbd5e1'}
                  strokeWidth={isFive ? 1.5 : 0.8}
                />
              );
            })}

            {/* hand */}
            <line x1={CX} y1={CY} x2={handPos.x} y2={handPos.y} className="dtp-dial-hand" />
            <circle cx={CX} cy={CY} r={4} className="dtp-dial-center" />
            {/* draggable tip */}
            <circle cx={handPos.x} cy={handPos.y} r={7} className="dtp-dial-tip" style={{ cursor: 'grab' }} />

            {/* numbers */}
            {clockMode === 'hour'
              ? HOUR_LABELS.map((h, i) => {
                  const pos    = posAt(i * 30, R);
                  const active = h12 === h;
                  return (
                    <g key={h} onClick={() => handleHourClick(h)} className="dtp-num-group">
                      <circle cx={pos.x} cy={pos.y} r={14} className={active ? 'dtp-num-bg--on' : 'dtp-num-bg'} />
                      <text x={pos.x} y={pos.y} textAnchor="middle" dominantBaseline="central"
                        className={active ? 'dtp-num--on' : 'dtp-num'}>
                        {h}
                      </text>
                    </g>
                  );
                })
              : TICK_LABELS.map((label, i) => {
                  const pos    = posAt(i * 30, R);
                  const val    = i * 5;
                  const active = Math.floor(selM / 5) === i && selM % 5 === 0 ? true : selM >= val && selM < val + 5 && i === Math.floor(selM / 5);
                  return (
                    <g key={label} onClick={() => handleMinuteClick(val)} className="dtp-num-group">
                      <circle cx={pos.x} cy={pos.y} r={12} className={active ? 'dtp-num-bg--on' : 'dtp-num-bg'} />
                      <text x={pos.x} y={pos.y} textAnchor="middle" dominantBaseline="central"
                        className={active ? 'dtp-num--on' : 'dtp-num'}>
                        {label}
                      </text>
                    </g>
                  );
                })
            }
          </svg>

          <p className="dtp-hint">
            {clockMode === 'hour' ? 'Drag or tap to set hour' : 'Drag or tap to set minute'}
          </p>
        </div>

      </div>
    </div>
  );
}
