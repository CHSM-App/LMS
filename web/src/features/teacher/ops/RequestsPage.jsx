import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../../api/client';
import { LiveKitDialog } from '../../live/LiveKitDialog';
import { Button, Input, Modal, PageHeader, Select, StatusBadge, Table, Textarea, useToast } from '../../../components';
import { Icon } from '../../../components/Icon';
import { formatDateTime, todayISO } from '../../../utils/format';

const initialsOf = (name = '') => name.trim().split(/\s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase() || '?';

function Person({ name, mobile, education, message }) {
  return (
    <div className="person">
      <span className="avatar avatar--md avatar--initials" aria-hidden="true">{initialsOf(name)}</span>
      <div className="person__text">
        <span className="person__name">{name}</span>
        <span className="person__meta">{[mobile, education].filter(Boolean).join(' · ')}</span>
        {message && <span className="person__note" title={message}>{message}</span>}
      </div>
    </div>
  );
}

const TILE_ICON = { pending: 'clock', scheduled: 'calendar', completed: 'checkCircle', approved: 'checkCircle', rejected: 'cancel' };

const toLocalInput = (iso) => (iso ? new Date(new Date(iso).getTime() - new Date().getTimezoneOffset() * 60000).toISOString().slice(0, 16) : '');

function ScheduleDialog({ request, onClose, onDone }) {
  const { t, i18n } = useTranslation();
  const [when, setWhen] = useState(toLocalInput(request.scheduledAt));
  const [link, setLink] = useState(request.joinUrl || '');
  const [error, setError] = useState('');
  const gen = useMutation({
    mutationFn: () => api.post(`/teacher/demo-requests/${request.id}/generate-link`),
    onSuccess: (res) => { setError(''); setLink(res.data.joinUrl); },
    onError: (e) => setError(e.message),
  });
  const m = useMutation({
    mutationFn: () => api.post(`/teacher/demo-requests/${request.id}/schedule`, { scheduledAt: new Date(when).toISOString() }),
    onSuccess: onDone,
    onError: (e) => setError(e.message),
  });
  const submit = () => (when ? m.mutate() : setError(t('requests.needWhen')));
  return (
    <Modal open title={t('requests.scheduleTitle', { name: request.name })} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={m.isPending} onClick={submit}>{t('requests.saveSchedule')}</Button></>}>
      <div className="sched">
        <div className="sched-summary">
          <span className="avatar avatar--md avatar--initials" aria-hidden="true">{initialsOf(request.name)}</span>
          <div className="sched-summary__text">
            <span className="sched-summary__name">{request.name}</span>
            <span className="sched-summary__meta">{[request.mobile, request.education].filter(Boolean).join(' · ')}</span>
          </div>
          <span className="sched-summary__course">{request.course.title}</span>
        </div>
        <section className="sched-section">
          <Input label={t('requests.when')} type="datetime-local" value={when} onChange={(e) => { setWhen(e.target.value); setError(''); }} required />
        </section>
        <section className="sched-section sched-section--link">
          <Input label={t('requests.demoLink')} value={link} readOnly placeholder="https://" hint={t('requests.roomHint')} />
          <Button variant="secondary" loading={gen.isPending} onClick={() => gen.mutate()}>{t('requests.generateLink')}</Button>
        </section>
        {error && <p className="field__error" role="alert">{error}</p>}
      </div>
    </Modal>
  );
}

// LiveKit: the teacher joins the demo as host inside this page (a dialog). The room opens for them whenever they press it
// (the API refuses once the demo is over).
function StartDemoButton({ request }) {
  const { t } = useTranslation();
  const [room, setRoom] = useState(null);
  const [roomFailed, setRoomFailed] = useState(false);
  const [error, setError] = useState('');
  const m = useMutation({
    mutationFn: () => api.post(`/teacher/demo-requests/${request.id}/start`),
    onSuccess: (res) => { setError(''); setRoom(res.data.livekit); },
    onError: (e) => setError(e.message),
  });
  return (
    <>
      <Button size="sm" loading={m.isPending} onClick={() => m.mutate()}><Icon name="play" size={14} /> {t('requests.startDemo')}</Button>
      {error && <p className="field__error" role="alert">{error}</p>}
      <LiveKitDialog livekit={room} failed={roomFailed} host title={request.course.title}
        onClose={() => { setRoom(null); setRoomFailed(false); }} onFailed={(err) => { setRoom(null); setRoomFailed((err && err.message) || true); }} />
    </>
  );
}

function WhatsAppCell({ request, onSent }) {
  const { t } = useTranslation();
  const [state, setState] = useState(request.whatsappSentAt ? { sent: true } : null);
  const m = useMutation({
    mutationFn: () => api.post(`/teacher/demo-requests/${request.id}/send-whatsapp`),
    onSuccess: (res) => {
      const d = res && res.data;
      // Link mode (temporary): nothing was sent by the server. Open WhatsApp with the message typed; the teacher presses Send.
      if (d && d.manual) {
        window.open(d.fallbackUrl, '_blank', 'noopener');
        setState({ sent: false, manual: true, fallbackUrl: d.fallbackUrl });
        return;
      }
      setState({ sent: true });
      onSent();
    },
    onError: (e) => setState({ sent: false, message: e.message, fallbackUrl: e.details && e.details.fallbackUrl }),
  });
  if (request.status !== 'scheduled') return '—';
  if (state && state.sent) return <span className="badge badge--approved">{t('requests.sent')}</span>;
  if (state && state.manual) {
    return <a href={state.fallbackUrl} target="_blank" rel="noreferrer">{t('requests.openWhatsApp')}</a>;
  }
  if (state && !state.sent) {
    return (
      <div className="stack" style={{ gap: 'var(--space-1)' }}>
        <span className="badge badge--rejected" title={state.message}>{t('requests.notSent')}</span>
        <div className="row">
          <Button variant="compact" size="sm" loading={m.isPending} onClick={() => m.mutate()}>{t('common.retry')}</Button>
          {state.fallbackUrl && <a href={state.fallbackUrl} target="_blank" rel="noreferrer">{t('requests.openWhatsApp')}</a>}
        </div>
      </div>
    );
  }
  return <Button variant="compact" size="sm" loading={m.isPending} onClick={() => m.mutate()}>{t('requests.sendWhatsApp')}</Button>;
}

export function ApproveDialog({ enrollment, onClose, onDone }) {
  const { t } = useTranslation();
  const batches = useQuery({ queryKey: ['teacher', 'batches', enrollment.course.id], queryFn: () => api.get(`/teacher/courses/${enrollment.course.id}/batches`) });
  const [batchId, setBatchId] = useState('');
  const [startDate, setStart] = useState(todayISO());
  const [endDate, setEnd] = useState('');
  const [error, setError] = useState('');
  const m = useMutation({
    mutationFn: () => api.post(`/teacher/enrollments/${enrollment.id}/approve`, { batchId: Number(batchId), startDate, endDate }),
    onSuccess: onDone,
    onError: (e) => setError(e.message),
  });
  const submit = () => {
    if (!batchId) return setError(t('requests.needBatch'));
    if (!startDate || !endDate) return setError(t('requests.needDates'));
    if (endDate < startDate) return setError(t('subscriptions.dateOrder'));
    return m.mutate();
  };
  const open = (batches.data?.data || []).filter((b) => b.status === 'active');
  return (
    <Modal open title={t('requests.approveTitle', { name: enrollment.student.name })} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={m.isPending} onClick={submit}>{t('requests.approveStudent')}</Button></>}>
      <p className="muted">{t('requests.approveIntro', { course: enrollment.course.title })}</p>
      <Select label={t('nav.batches')} value={batchId} placeholder={t('requests.chooseBatch')} onChange={(e) => setBatchId(e.target.value)} required
        options={open.map((b) => ({ value: String(b.id), label: b.maxStudents ? `${b.name} (${b.studentCount}/${b.maxStudents})` : b.name }))} />
      <div className="grid grid--2">
        <Input label={t('subscriptions.startDate')} type="date" value={startDate} onChange={(e) => setStart(e.target.value)} required />
        <Input label={t('subscriptions.endDate')} type="date" value={endDate} onChange={(e) => setEnd(e.target.value)} required />
      </div>
      {error && <p className="field__error" role="alert">{error}</p>}
    </Modal>
  );
}

function RejectDialog({ title, onClose, onSubmit, saving, needsReason }) {
  const { t } = useTranslation();
  const [reason, setReason] = useState('');
  const [error, setError] = useState('');
  const submit = () => {
    if (needsReason && reason.trim().length < 5) return setError(t('validation.minReason'));
    return onSubmit(reason.trim());
  };
  return (
    <Modal open title={title} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button variant="danger" loading={saving} onClick={submit}>{t('teacherRequests.reject')}</Button></>}>
      {needsReason ? <Textarea label={t('common.reason')} value={reason} onChange={(e) => setReason(e.target.value)} error={error} hint={t('requests.reasonHint')} required /> : <p>{t('requests.rejectDemoIntro')}</p>}
    </Modal>
  );
}

export default function RequestsPage() {
  const { t, i18n } = useTranslation();
  const qc = useQueryClient();
  const toast = useToast();
  const [tab, setTab] = useState('demo');
  const [status, setStatus] = useState('');
  const [dialog, setDialog] = useState(null);
  const demos = useQuery({ queryKey: ['teacher', 'demos', status], queryFn: () => api.get('/teacher/demo-requests', status ? { status } : undefined), enabled: tab === 'demo' });
  const enrolls = useQuery({ queryKey: ['teacher', 'enrollments', status], queryFn: () => api.get('/teacher/enrollments', status ? { status } : undefined), enabled: tab === 'enroll' });
  // Unfiltered list only feeds the summary tile counts; same key as the "All" view so it is fetched once.
  const allDemos = useQuery({ queryKey: ['teacher', 'demos', ''], queryFn: () => api.get('/teacher/demo-requests'), enabled: tab === 'demo' && status !== '' });
  const allEnrolls = useQuery({ queryKey: ['teacher', 'enrollments', ''], queryFn: () => api.get('/teacher/enrollments'), enabled: tab === 'enroll' && status !== '' });
  const refresh = () => {
    setDialog(null);
    qc.invalidateQueries({ queryKey: ['teacher'] });
  };
  const rowClass = (r) => `req-row req-row--${r.status}`;
  const act = useMutation({
    mutationFn: ({ path, body }) => api.post(path, body),
    onSuccess: refresh,
    onError: (e) => toast.show({ kind: 'error', message: e.message }),
  });

  const demoColumns = [
    { key: 'name', header: t('requests.student'), sortValue: (r) => (r.name || (r.student && r.student.name) || '').toLowerCase(), render: (r) => <Person name={r.name} mobile={r.mobile} education={r.education} message={r.message} /> },
    { key: 'course', header: t('nav.courses'), sortValue: (r) => r.course.title, render: (r) => <span className="cell-course cell-ico"><Icon name="book" size={16} />{r.course.title}</span> },
    { key: 'scheduledAt', header: t('requests.when'), sortValue: (r) => r.scheduledAt && new Date(r.scheduledAt).getTime(), render: (r) => (r.scheduledAt ? <span className="nowrap cell-ico"><Icon name="calendar" size={16} />{formatDateTime(r.scheduledAt, i18n.language)}</span> : <span className="muted">—</span>) },
    {
      key: 'status', header: t('common.status'), sortValue: (r) => r.status,
      render: (r) => (
        <div className="req-status">
          <StatusBadge status={r.status} />
          {r.status === 'scheduled' && <WhatsAppCell request={r} onSent={() => qc.invalidateQueries({ queryKey: ['teacher', 'demos'] })} />}
        </div>
      ),
    },
    {
      key: 'actions', header: '', align: 'right',
      render: (r) => (['pending', 'scheduled'].includes(r.status) ? (
        <div className="row-actions row-actions--one">
          <Button variant="compact" size="sm" onClick={() => setDialog({ kind: 'schedule', item: r })}><Icon name="clock" size={14} /> {r.status === 'pending' ? t('requests.schedule') : t('requests.reschedule')}</Button>
          {r.status === 'scheduled' && <StartDemoButton request={r} />}
          {r.status === 'scheduled' && <Button variant="ghost" size="sm" onClick={() => act.mutate({ path: `/teacher/demo-requests/${r.id}/complete` })}>{t('requests.markDone')}</Button>}
          <Button variant="ghost" size="sm" onClick={() => setDialog({ kind: 'rejectDemo', item: r })}>{t('requests.markRejected')}</Button>
        </div>
      ) : '—'),
    },
  ];
  const enrollColumns = [
    { key: 'name', header: t('requests.student'), sortValue: (r) => (r.name || (r.student && r.student.name) || '').toLowerCase(), render: (r) => <Person name={r.student.name} mobile={r.student.mobile} education={r.student.education} message={r.message} /> },
    { key: 'course', header: t('nav.courses'), sortValue: (r) => r.course.title, render: (r) => <span className="cell-course">{r.course.title}</span> },
    { key: 'requestedAt', header: t('common.date'), sortValue: (r) => new Date(r.requestedAt).getTime(), render: (r) => <span className="nowrap">{formatDateTime(r.requestedAt, i18n.language)}</span> },
    { key: 'status', header: t('common.status'), sortValue: (r) => r.status, render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'actions', header: t('common.actions'), align: 'right',
      render: (r) => (r.status === 'pending' ? (
        <div className="row-actions">
          <Button variant="compact" size="sm" onClick={() => setDialog({ kind: 'approve', item: r })}>{t('requests.approve')}</Button>
          <Button variant="ghost" size="sm" onClick={() => setDialog({ kind: 'rejectEnroll', item: r })}>{t('teacherRequests.reject')}</Button>
        </div>
      ) : r.batch ? <span className="req-batch">{r.batch.name}</span> : <span className="muted">—</span>),
    },
  ];
  const statusOptions = tab === 'demo' ? ['', 'pending', 'scheduled', 'completed', 'rejected'] : ['', 'pending', 'approved', 'rejected'];

  return (
    <>
      <PageHeader title={t('nav.requests')} subtitle={t('requests.subtitle')} />
      <div className="req">
        <div className="req-toolbar">
          <div className="req-tabs" role="tablist">
            <button type="button" role="tab" className="req-tabs__tab" aria-selected={tab === 'demo'} onClick={() => { setTab('demo'); setStatus(''); }}><Icon name="video" size={16} />{t('requests.demoTab')}</button>
            <button type="button" role="tab" className="req-tabs__tab" aria-selected={tab === 'enroll'} onClick={() => { setTab('enroll'); setStatus(''); }}><Icon name="users" size={16} />{t('requests.enrollTab')}</button>
          </div>
        </div>
        <div className="req-tiles" role="group" aria-label={t('common.status')}>
          {statusOptions.map((s) => {
            const all = (tab === 'demo' ? (status === '' ? demos : allDemos) : (status === '' ? enrolls : allEnrolls)).data?.data;
            const count = all ? (s ? all.filter((r) => r.status === s).length : all.length) : null;
            return (
              <button key={s || 'all'} type="button" className={`req-tile req-tile--${s || 'all'}`} aria-pressed={status === s} onClick={() => setStatus(s)}>
                <span className="req-tile__icon"><Icon name={TILE_ICON[s] || 'inbox'} size={20} /></span>
                <span className="req-tile__text">
                  <span className="req-tile__count">{count ?? '–'}</span>
                  <span className="req-tile__label">{s ? t(`status.${s}`) : t('common.all')}</span>
                </span>
                <Icon name="chevronRight" size={16} className="req-tile__go" />
              </button>
            );
          })}
        </div>
        {tab === 'demo' ? (
          <Table rowClassName={rowClass} columns={demoColumns} rows={demos.data?.data} loading={demos.isLoading} error={demos.error?.message} onRetry={demos.refetch} empty={t('requests.noDemos')} />
        ) : (
          <Table rowClassName={rowClass} columns={enrollColumns} rows={enrolls.data?.data} loading={enrolls.isLoading} error={enrolls.error?.message} onRetry={enrolls.refetch} empty={t('requests.noEnrollments')} />
        )}
      </div>
      {dialog?.kind === 'schedule' && <ScheduleDialog request={dialog.item} onClose={() => setDialog(null)} onDone={refresh} />}
      {dialog?.kind === 'approve' && <ApproveDialog enrollment={dialog.item} onClose={() => setDialog(null)} onDone={() => { toast.show({ message: t('requests.approved') }); refresh(); }} />}
      {dialog?.kind === 'rejectDemo' && (
        <RejectDialog title={t('requests.rejectDemoTitle', { name: dialog.item.name })} saving={act.isPending} onClose={() => setDialog(null)}
          onSubmit={() => act.mutate({ path: `/teacher/demo-requests/${dialog.item.id}/reject` })} />
      )}
      {dialog?.kind === 'rejectEnroll' && (
        <RejectDialog needsReason title={t('requests.rejectEnrollTitle', { name: dialog.item.student.name })} saving={act.isPending} onClose={() => setDialog(null)}
          onSubmit={(reason) => act.mutate({ path: `/teacher/enrollments/${dialog.item.id}/reject`, body: { reason } })} />
      )}
    </>
  );
}
