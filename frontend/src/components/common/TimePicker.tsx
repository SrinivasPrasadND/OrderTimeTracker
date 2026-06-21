import { useState, useRef, useCallback, useEffect } from 'react';
import './TimePicker.css';

interface Props {
  value: string; // "HH:mm" 24-hour
  onChange: (v: string) => void;
}

/* helpers */

function parseTime(value: string) {
  if (!value) {
    const now = new Date();
    return { h24: now.getHours(), minutes: now.getMinutes() };
  }
  const [h, m] = value.split(':').map(Number);
  return { h24: isNaN(h) ? 0 : h, minutes: isNaN(m) ? 0 : m };
}

function buildTime(h: number, m: number): string {
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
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

export default function TimePicker({ value, onChange }: Props) {
  const { h24: selH, minutes: selM } = parseTime(value);
  const [clockMode, setClockMode] = useState<'hour' | 'minute'>('hour');

  const [editingHour,   setEditingHour]   = useState(false);
  const [editingMinute, setEditingMinute] = useState(false);
  const [editHourVal,   setEditHourVal]   = useState('');
  const [editMinVal,    setEditMinVal]    = useState('');

  const ampm: 'AM' | 'PM' = selH >= 12 ? 'PM' : 'AM';
  const h12 = selH === 0 ? 12 : selH > 12 ? selH - 12 : selH;

  const handleHourClick = (h: number) => {
    let h24 = h;
    if (ampm === 'PM' && h !== 12) h24 = h + 12;
    if (ampm === 'AM' && h === 12) h24 = 0;
    onChange(buildTime(h24, selM));
    setClockMode('minute');
  };

  const handleMinuteClick = (m: number) => onChange(buildTime(selH, m));

  const handleAmPm = (ap: 'AM' | 'PM') => {
    if (ap === ampm) return;
    let h24 = selH;
    if (ap === 'PM' && selH < 12) h24 = selH + 12;
    if (ap === 'AM' && selH >= 12) h24 = selH - 12;
    onChange(buildTime(h24, selM));
  };

  const commitHour = (raw: string) => {
    setEditingHour(false);
    const n = parseInt(raw, 10);
    if (isNaN(n) || n < 1 || n > 12) return;
    let h24 = n;
    if (ampm === 'PM' && n !== 12) h24 = n + 12;
    if (ampm === 'AM' && n === 12) h24 = 0;
    onChange(buildTime(h24, selM));
  };

  const commitMinute = (raw: string) => {
    setEditingMinute(false);
    const n = parseInt(raw, 10);
    if (isNaN(n) || n < 0 || n > 59) return;
    onChange(buildTime(selH, n));
  };

  /* drag */
  const svgRef   = useRef<SVGSVGElement>(null);
  const dragging = useRef(false);

  const applyAngle = useCallback((deg: number) => {
    if (clockMode === 'hour') {
      let h = Math.round(deg / 30) % 12;
      if (h === 0) h = 12;
      let h24 = h;
      if (ampm === 'PM' && h !== 12) h24 = h + 12;
      if (ampm === 'AM' && h === 12) h24 = 0;
      onChange(buildTime(h24, selM));
    } else {
      let m = Math.round(deg / 6) % 60;
      if (m < 0) m += 60;
      onChange(buildTime(selH, m));
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [clockMode, ampm, selH, selM]);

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
    if ((e.target as Element).closest('.tp-num-group')) return;
    dragging.current = true;
    if (svgRef.current) applyAngle(angleFromPointer(svgRef.current, e.clientX, e.clientY));
  };

  /* SVG geometry */
  const handAngle = clockMode === 'hour' ? (h12 % 12) * 30 : selM * 6;
  const handPos   = posAt(handAngle, R);

  return (
    <div className="tp-root">
      {/* Digital display */}
      <div className="tp-display">
        {editingHour ? (
          <input
            className="tp-seg tp-seg--edit"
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
            className={`tp-seg${clockMode === 'hour' ? ' tp-seg--active' : ''}`}
            title="Click to type hour"
            onClick={() => { setClockMode('hour'); setEditingHour(true); setEditHourVal(String(h12)); }}
          >
            {String(h12).padStart(2, '0')}
          </button>
        )}
        <span className="tp-colon">:</span>
        {editingMinute ? (
          <input
            className="tp-seg tp-seg--edit"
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
            className={`tp-seg${clockMode === 'minute' ? ' tp-seg--active' : ''}`}
            title="Click to type minute"
            onClick={() => { setClockMode('minute'); setEditingMinute(true); setEditMinVal(String(selM).padStart(2, '0')); }}
          >
            {String(selM).padStart(2, '0')}
          </button>
        )}
        <div className="tp-ampm">
          <button className={`tp-ampm-btn${ampm === 'AM' ? ' tp-ampm-btn--on' : ''}`} onClick={() => handleAmPm('AM')}>AM</button>
          <button className={`tp-ampm-btn${ampm === 'PM' ? ' tp-ampm-btn--on' : ''}`} onClick={() => handleAmPm('PM')}>PM</button>
        </div>
      </div>

      {/* SVG Dial */}
      <svg
        ref={svgRef}
        viewBox="0 0 200 200"
        className="tp-dial"
        onPointerDown={handleDialPointerDown}
        style={{ touchAction: 'none', cursor: 'crosshair' }}
      >
        <circle cx={CX} cy={CY} r={R + 18} className="tp-track" />

        {/* minute tick marks */}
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
        <line x1={CX} y1={CY} x2={handPos.x} y2={handPos.y} className="tp-hand" />
        <circle cx={CX} cy={CY} r={4} className="tp-center" />
        <circle cx={handPos.x} cy={handPos.y} r={7} className="tp-tip" style={{ cursor: 'grab' }} />

        {/* numbers */}
        {clockMode === 'hour'
          ? HOUR_LABELS.map((h, i) => {
              const pos    = posAt(i * 30, R);
              const active = h12 === h;
              return (
                <g key={h} onClick={() => handleHourClick(h)} className="tp-num-group">
                  <circle cx={pos.x} cy={pos.y} r={14} className={active ? 'tp-num-bg--on' : 'tp-num-bg'} />
                  <text x={pos.x} y={pos.y} textAnchor="middle" dominantBaseline="central"
                    className={active ? 'tp-num--on' : 'tp-num'}>
                    {h}
                  </text>
                </g>
              );
            })
          : TICK_LABELS.map((label, i) => {
              const pos    = posAt(i * 30, R);
              const val    = i * 5;
              const active = Math.floor(selM / 5) === i;
              return (
                <g key={label} onClick={() => handleMinuteClick(val)} className="tp-num-group">
                  <circle cx={pos.x} cy={pos.y} r={12} className={active ? 'tp-num-bg--on' : 'tp-num-bg'} />
                  <text x={pos.x} y={pos.y} textAnchor="middle" dominantBaseline="central"
                    className={active ? 'tp-num--on' : 'tp-num'}>
                    {label}
                  </text>
                </g>
              );
            })
        }
      </svg>

      <p className="tp-hint">
        {clockMode === 'hour' ? 'Drag or tap to set hour' : 'Drag or tap to set minute'}
      </p>
    </div>
  );
}
