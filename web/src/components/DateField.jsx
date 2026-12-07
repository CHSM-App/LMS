import { useEffect, useId, useState } from 'react';
import { createPortal } from 'react-dom';
import { useTranslation } from 'react-i18next';
import { Icon } from './Icon';

// Branded date (+ optional time) picker that opens as a centred dialog: step 1 is the day, step 2 the time.
// Value: 'YYYY-MM-DD', or 'YYYY-MM-DDTHH:mm' with `withTime`. onChange({ target: { value } }) so it replaces <Input type="date|datetime-local">.
// shortcut: no arrow-key grid navigation (day buttons are Tab-able), add it if keyboard-only use matters.
const pad = (n) => String(n).padStart(2, '0');
const ymd = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
const parse = (v) => {
  const m = /^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?/.exec(v || '');
  return m ? { date: new Date(+m[1], +m[2] - 1, +m[3]), h: +(m[4] ?? 10), mi: +(m[5] ?? 0) } : null;
};

function PickerDialog({ label, onClose, children }) {
  useEffect(() => {
    const key = (e) => { if (e.key === 'Escape') onClose(); };
    document.addEventListener('keydown', key);
    return () => document.removeEventListener('keydown', key);
  }, [onClose]);
  return createPortal(
    <div className="picker" onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}>
      <div className="picker__panel" role="dialog" aria-modal="true" aria-label={label}>{children}</div>
    </div>,
    document.body,
  );
}

export function DateField({ label, value, onChange, withTime = false, required, error, hint, min, id: idProp }) {
  const { t, i18n } = useTranslation();
  const auto = useId();
  const id = idProp || auto;
  const lang = i18n.language;
  const [open, setOpen] = useState(false);
  const [step, setStep] = useState('date');
  const cur = parse(value);
  const [view, setView] = useState({ y: 0, m: 0 });
  const emit = (v) => onChange({ target: { value: v } });
  const compose = (d, h, mi) => (withTime ? `${ymd(d)}T${pad(h)}:${pad(mi)}` : ymd(d));
  const time = { h: cur?.h ?? 10, mi: cur?.mi ?? 0 };
  const [pane, setPane] = useState('days'); // days | months | years: tap the month or year in the header to jump
  const [yearBase, setYearBase] = useState(0);
  const [mode, setMode] = useState('hour'); // which part the clock is setting
  const h12 = time.h % 12 === 0 ? 12 : time.h % 12;
  const pm = time.h >= 12;

  const start = new Date(view.y, view.m, 1 - new Date(view.y, view.m, 1).getDay());
  const days = Array.from({ length: 42 }, (_, i) => new Date(start.getFullYear(), start.getMonth(), start.getDate() + i));
  const weekdays = Array.from({ length: 7 }, (_, i) => new Date(2023, 0, 1 + i).toLocaleDateString(lang, { weekday: 'short' }));
  const shift = (n) => setView((v) => { const d = new Date(v.y, v.m + n, 1); return { y: d.getFullYear(), m: d.getMonth() }; });
  const todayStr = ymd(new Date());
  const pick = (d) => { emit(compose(d, time.h, time.mi)); if (withTime) { setStep('time'); setMode('hour'); } else setOpen(false); };
  const setTime = (h, mi) => emit(compose(cur.date, h, mi));
  const setH12 = (x, isPm) => setTime((x % 12) + (isPm ? 12 : 0), time.mi);
  const close = () => setOpen(false);
  // Click / drag on the dial: the angle from 12 o'clock gives the hour (30°) or the exact minute (6°).
  const onDial = (e, final) => {
    const r = e.currentTarget.getBoundingClientRect();
    const deg = (Math.atan2(e.clientX - (r.left + r.width / 2), -(e.clientY - (r.top + r.height / 2))) * 180) / Math.PI;
    const a = (deg + 360) % 360;
    if (mode === 'hour') {
      if (final) { setH12(Math.round(a / 30) % 12 || 12, pm); setMode('minute'); }
    } else setTime(time.h, Math.round(a / 6) % 60);
  };
  const shown = cur
    ? (withTime
      ? new Date(cur.date.getFullYear(), cur.date.getMonth(), cur.date.getDate(), cur.h, cur.mi).toLocaleString(lang, { day: 'numeric', month: 'short', year: 'numeric', hour: 'numeric', minute: '2-digit' })
      : cur.date.toLocaleDateString(lang, { day: 'numeric', month: 'short', year: 'numeric' }))
    : '';

  return (
    <div className={`field${error ? ' field--error' : ''}`}>
      {label && <label className="field__label" htmlFor={id}>{label}{required && <span className="field__required" aria-hidden="true"> *</span>}</label>}
      <button type="button" id={id} className="input datefield__btn" aria-haspopup="dialog" aria-expanded={open} aria-required={required || undefined}
        onClick={() => { const n = cur?.date || new Date(); setView({ y: n.getFullYear(), m: n.getMonth() }); setStep('date'); setPane('days'); setMode('hour'); setOpen(true); }}>
        <span className={shown ? '' : 'datefield__ph'}>{shown || (withTime ? t('datePicker.pickDateTime') : t('datePicker.pickDate'))}</span>
        <Icon name="calendar" size={18} className="datefield__icon" />
      </button>
      {open && (
        <PickerDialog label={label || t('datePicker.pickDate')} onClose={close}>
          {step === 'date' ? (
            <>
              <div className="datefield__nav">
                <button type="button" className="datefield__arrow datefield__arrow--prev" aria-label={t('datePicker.prev')} onClick={() => (pane === 'years' ? setYearBase((y) => y - 12) : shift(-1))}><Icon name="chevronRight" size={16} /></button>
                <span className="datefield__title">
                  <button type="button" className={`datefield__head${pane === 'months' ? ' is-on' : ''}`} aria-label={t('datePicker.month')} onClick={() => setPane(pane === 'months' ? 'days' : 'months')}>{new Date(view.y, view.m, 1).toLocaleDateString(lang, { month: 'long' })}</button>
                  <button type="button" className={`datefield__head${pane === 'years' ? ' is-on' : ''}`} aria-label={t('datePicker.year')} onClick={() => { setYearBase(view.y - 5); setPane(pane === 'years' ? 'days' : 'years'); }}>{view.y}</button>
                </span>
                <button type="button" className="datefield__arrow" aria-label={t('datePicker.next')} onClick={() => (pane === 'years' ? setYearBase((y) => y + 12) : shift(1))}><Icon name="chevronRight" size={16} /></button>
              </div>
              {pane === 'months' && (
                <div className="datefield__chips datefield__chips--3" role="group" aria-label={t('datePicker.month')}>
                  {Array.from({ length: 12 }, (_, i) => i).map((i) => (
                    <button key={i} type="button" aria-pressed={i === view.m} className={`datefield__chip${i === view.m ? ' is-on' : ''}`}
                      onClick={() => { setView((v) => ({ ...v, m: i })); setPane('days'); }}>{new Date(2000, i, 1).toLocaleDateString(lang, { month: 'short' })}</button>
                  ))}
                </div>
              )}
              {pane === 'years' && (
                <div className="datefield__chips datefield__chips--3" role="group" aria-label={t('datePicker.year')}>
                  {Array.from({ length: 12 }, (_, i) => yearBase + i).map((y) => (
                    <button key={y} type="button" aria-pressed={y === view.y} className={`datefield__chip${y === view.y ? ' is-on' : ''}`}
                      onClick={() => { setView((v) => ({ ...v, y })); setPane('days'); }}>{y}</button>
                  ))}
                </div>
              )}
              {pane === 'days' && (
              <>
              <div className="datefield__grid" role="grid">
                {weekdays.map((w) => <span key={w} className="datefield__wd">{w}</span>)}
                {days.map((d) => {
                  const s = ymd(d);
                  const on = cur && s === ymd(cur.date);
                  return (
                    <button key={s} type="button" disabled={!!min && s < min.slice(0, 10)} onClick={() => pick(d)} aria-pressed={!!on}
                      className={`datefield__day${d.getMonth() !== view.m ? ' is-out' : ''}${s === todayStr ? ' is-today' : ''}${on ? ' is-on' : ''}`}>{d.getDate()}</button>
                  );
                })}
              </div>
              <div className="datefield__foot">
                <button type="button" className="datefield__link" onClick={() => { emit(''); close(); }}>{t('datePicker.clear')}</button>
                <button type="button" className="datefield__link" onClick={() => pick(new Date())}>{t('datePicker.today')}</button>
              </div>
              </>
              )}
            </>
          ) : (
            <>
              <div className="datefield__nav">
                <button type="button" className="datefield__arrow datefield__arrow--prev" aria-label={t('datePicker.back')} onClick={() => setStep('date')}><Icon name="chevronRight" size={16} /></button>
                <strong>{cur.date.toLocaleDateString(lang, { weekday: 'short', day: 'numeric', month: 'short', year: 'numeric' })}</strong>
                <span className="datefield__arrow" aria-hidden="true" />
              </div>
              <p className="datefield__clock" aria-live="polite">
                <button type="button" className={`datefield__part${mode === 'hour' ? ' is-on' : ''}`} onClick={() => setMode('hour')}>{pad(h12)}</button>:
                <button type="button" className={`datefield__part${mode === 'minute' ? ' is-on' : ''}`} onClick={() => setMode('minute')}>{pad(time.mi)}</button>
                <span className="datefield__ampm">
                  {['AM', 'PM'].map((x) => <button key={x} type="button" aria-pressed={(x === 'PM') === pm} className={`datefield__ap${(x === 'PM') === pm ? ' is-on' : ''}`} onClick={() => setH12(h12, x === 'PM')}>{x}</button>)}
                </span>
              </p>
              <svg className="datefield__dial" viewBox="0 0 220 220" role="img" aria-label={t('datePicker.clock')}
                onClick={(e) => onDial(e, true)} onMouseMove={(e) => { if (e.buttons === 1 && mode === 'minute') onDial(e, false); }}>
                <circle cx="110" cy="110" r="106" className="datefield__face" />
                {(() => {
                  const val = mode === 'hour' ? h12 % 12 : time.mi;
                  const ang = ((mode === 'hour' ? val * 30 : val * 6) * Math.PI) / 180;
                  const hx = 110 + 74 * Math.sin(ang);
                  const hy = 110 - 74 * Math.cos(ang);
                  return (
                    <>
                      <line x1="110" y1="110" x2={hx} y2={hy} className="datefield__hand" />
                      <circle cx="110" cy="110" r="4" className="datefield__hub" />
                      <circle cx={hx} cy={hy} r="17" className="datefield__knob" />
                    </>
                  );
                })()}
                {Array.from({ length: 12 }, (_, i) => {
                  const n = mode === 'hour' ? (i === 0 ? 12 : i) : i * 5;
                  const a = (i * 30 * Math.PI) / 180;
                  const on = mode === 'hour' ? n === h12 : n === time.mi;
                  return <text key={i} x={110 + 74 * Math.sin(a)} y={110 - 74 * Math.cos(a)} textAnchor="middle" dominantBaseline="central" className={`datefield__num${on ? ' is-on' : ''}`}>{mode === 'hour' ? n : pad(n)}</text>;
                })}
              </svg>
              {mode === 'minute' && (
                <div className="datefield__fine">
                  <button type="button" className="datefield__link" aria-label="-1" onClick={() => setTime(time.h, (time.mi + 59) % 60)}>−1</button>
                  <span>{t('datePicker.minute')}</span>
                  <button type="button" className="datefield__link" aria-label="+1" onClick={() => setTime(time.h, (time.mi + 1) % 60)}>+1</button>
                </div>
              )}
              <div className="datefield__foot datefield__foot--end">
                <span className="datefield__picked">{shown}</span>
                <button type="button" className="datefield__done" onClick={close}>{t('datePicker.done')}</button>
              </div>
            </>
          )}
        </PickerDialog>
      )}
      {hint && !error && <p className="field__hint">{hint}</p>}
      {error && <p className="field__error" role="alert">{error}</p>}
    </div>
  );
}
