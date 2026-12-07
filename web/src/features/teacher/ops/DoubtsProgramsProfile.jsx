import { forwardRef, useEffect, useImperativeHandle, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api, fileUrl } from '../../../api/client';
import { Button, Card, DateField, EmptyState, Input, Modal, PageHeader, Select, Spinner, StatusBadge, Textarea, useToast } from '../../../components';
import { formatDateTime } from '../../../utils/format';
import { Icon } from '../../../components/Icon';
import { uploadSmall } from '../../../utils/upload';
import { useCourseModules } from '../exams/useCourseModules';
import { toCourseInput } from '../courses/courseInput';

export function DoubtsPage() {
  const { t, i18n } = useTranslation();
  const qc = useQueryClient();
  const toast = useToast();
  const [status, setStatus] = useState('open');
  const [replying, setReplying] = useState(null);
  const [reply, setReply] = useState('');
  const q = useQuery({ queryKey: ['teacher', 'doubts', status], queryFn: () => api.get('/teacher/doubts', { status: status || undefined }) });
  const send = useMutation({
    mutationFn: () => api.post(`/teacher/doubts/${replying.id}/reply`, { reply }),
    onSuccess: () => {
      toast.show({ message: t('doubts.replied') });
      setReplying(null);
      setReply('');
      qc.invalidateQueries({ queryKey: ['teacher'] });
    },
    onError: (e) => toast.show({ kind: 'error', message: e.message }),
  });
  return (
    <>
      <PageHeader title={t('nav.doubts')} subtitle={t('doubts.subtitle')} />
      <div className="tabs-pill" role="tablist" aria-label={t('common.status')}>
        {['', 'open', 'answered', 'closed'].map((s) => (
          <button key={s} type="button" role="tab" aria-selected={status === s} className={`tabs-pill__tab${status === s ? ' is-on' : ''}`} onClick={() => setStatus(s)}>
            {s ? t(`status.${s}`) : t('common.all')}
          </button>
        ))}
      </div>
      {q.isLoading && <Spinner label={t('common.loading')} />}
      {q.data && q.data.data.length === 0 && <EmptyState title={t('doubts.empty')} />}
      <div className="doubts">
        {q.data?.data.map((d) => (
          <article key={d.id} className="doubt">
            <header className="doubt__head">
              <span className="person__avatar" aria-hidden="true">{(d.student.name || '?').trim().split(/\s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase()}</span>
              <div className="doubt__who">
                <strong>{d.student.name}</strong>
                <span className="doubt__meta">{d.course.title} · {formatDateTime(d.createdAt, i18n.language)}</span>
              </div>
              <StatusBadge status={d.status} />
            </header>
            <p className="doubt__q">{d.question}</p>
            {d.attachmentUrl && <a className="doubt__att" href={fileUrl(d.attachmentUrl)} target="_blank" rel="noreferrer">{t('doubts.attachment')}</a>}
            {d.reply && <blockquote className="doubt__reply">{d.reply}</blockquote>}
            {d.status !== 'closed' && (
              <footer className="doubt__foot">
                <Button variant="compact" size="sm" onClick={() => { setReplying(d); setReply(d.reply || ''); }}>{d.reply ? t('doubts.editReply') : t('doubts.reply')}</Button>
              </footer>
            )}
          </article>
        ))}
      </div>
      <Modal open={!!replying} title={t('doubts.replyTo', { name: replying?.student.name })} onClose={() => setReplying(null)}
        footer={<><Button variant="secondary" onClick={() => setReplying(null)}>{t('common.cancel')}</Button><Button loading={send.isPending} disabled={!reply.trim()} onClick={() => send.mutate()}>{t('doubts.sendReply')}</Button></>}>
        {replying && <p className="muted">{replying.question}</p>}
        <Textarea label={t('doubts.yourReply')} value={reply} onChange={(e) => setReply(e.target.value)} maxLength={2000} rows={5} required />
      </Modal>
    </>
  );
}

export function ProgramsPage() {
  const { t, i18n } = useTranslation();
  const qc = useQueryClient();
  const toast = useToast();
  const { courses } = useCourseModules('');
  const [dialog, setDialog] = useState(null);
  const list = useQuery({ queryKey: ['teacher', 'programs'], queryFn: () => api.get('/teacher/programs') });
  const [deleting, setDeleting] = useState(null);
  const del = useMutation({ mutationFn: (id) => api.del(`/teacher/programs/${id}`), onSuccess: () => { setDeleting(null); qc.invalidateQueries({ queryKey: ['teacher', 'programs'] }); } });
  return (
    <>
      <PageHeader title={t('nav.programs')} subtitle={t('programs.subtitle')} actions={<Button onClick={() => setDialog({})}>{t('programs.add')}</Button>} />
      {list.isLoading && <Spinner label={t('common.loading')} />}
      {list.error && <p className="field__error" role="alert">{list.error.message}</p>}
      {list.data && list.data.data.length === 0 && <EmptyState title={t('programs.empty')} />}
      <ul className="prog-list">
        {list.data?.data.map((p) => {
          const d = new Date(p.startsAt);
          return (
            <li key={p.id} className={`prog${d < new Date() ? ' prog--past' : ''}`}>
              <div className="prog__date" aria-hidden="true">
                <span className="prog__day">{d.toLocaleDateString(i18n.language, { day: '2-digit' })}</span>
                <span className="prog__month">{d.toLocaleDateString(i18n.language, { month: 'short' })}</span>
              </div>
              <div className="prog__body">
                <h3 className="prog__title">{p.title}</h3>
                <p className="prog__meta"><Icon name="clock" size={14} /> {formatDateTime(p.startsAt, i18n.language)}</p>
                <div className="prog__tags">
                  <span className="badge badge--info">{p.course ? p.course.title : t('nav.courses')}</span>
                  <span className="badge badge--neutral">{p.batch ? p.batch.name : t('liveClasses.allBatches')}</span>
                </div>
              </div>
              <div className="prog__actions">
                <Button variant="secondary" size="sm" onClick={() => setDialog({ item: p })}>{t('common.edit')}</Button>
                <Button variant="ghost" size="sm" className="btn-delete" aria-label={`${t('common.delete')}: ${p.title}`} title={t('common.delete')} onClick={() => setDeleting(p)}><Icon name="trash" size={18} /></Button>
              </div>
            </li>
          );
        })}
      </ul>
      {deleting && (
        <Modal open title={t('programs.deleteTitle')} onClose={() => setDeleting(null)}
          footer={<><Button variant="secondary" onClick={() => setDeleting(null)}>{t('common.cancel')}</Button><Button variant="danger" loading={del.isPending} onClick={() => del.mutate(deleting.id)}>{t('common.delete')}</Button></>}>
          <p>{t('programs.deleteBody', { title: deleting.title })}</p>
        </Modal>
      )}
      {dialog && <ProgramDialog item={dialog.item} courses={courses} onClose={() => setDialog(null)} onDone={() => { setDialog(null); toast.show({ message: t('common.saved') }); qc.invalidateQueries({ queryKey: ['teacher', 'programs'] }); }} />}
    </>
  );
}

function ProgramDialog({ item, courses, onClose, onDone }) {
  const { t } = useTranslation();
  const toLocal = (iso) => (iso ? new Date(new Date(iso).getTime() - new Date().getTimezoneOffset() * 60000).toISOString().slice(0, 16) : '');
  const [f, setF] = useState({ title: item?.title || '', startsAt: toLocal(item?.startsAt), courseId: item?.course ? String(item.course.id) : '', batchId: item?.batch ? String(item.batch.id) : '' });
  const [error, setError] = useState('');
  const batches = useQuery({ queryKey: ['teacher', 'batches', Number(f.courseId)], queryFn: () => api.get(`/teacher/courses/${f.courseId}/batches`), enabled: !!f.courseId });
  const m = useMutation({
    mutationFn: () => {
      const body = { title: f.title.trim(), startsAt: new Date(f.startsAt).toISOString(), courseId: f.courseId ? Number(f.courseId) : null, batchId: f.batchId ? Number(f.batchId) : null };
      return item ? api.put(`/teacher/programs/${item.id}`, body) : api.post('/teacher/programs', body);
    },
    onSuccess: onDone,
    onError: (e) => setError(e.message),
  });
  const set = (k) => (e) => setF((x) => ({ ...x, [k]: e.target.value }));
  return (
    <Modal open title={item ? t('programs.edit') : t('programs.add')} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={m.isPending} onClick={() => (f.title.trim() && f.startsAt ? m.mutate() : setError(t('validation.required')))}>{t('common.save')}</Button></>}>
      <Input label={t('programs.title')} value={f.title} onChange={set('title')} required />
      <DateField label={t('requests.when')} withTime value={f.startsAt} onChange={set('startsAt')} required />
      <div className="grid grid--2">
      <Select label={t('programs.course')} value={f.courseId} onChange={(e) => setF((x) => ({ ...x, courseId: e.target.value, batchId: '' }))}
        options={[{ value: '', label: '—' }, ...courses.map((c) => ({ value: String(c.id), label: c.title }))]} />
      <Select label={t('nav.batches')} value={f.batchId} onChange={set('batchId')} disabled={!f.courseId}
        options={[{ value: '', label: t('liveClasses.allBatches') }, ...(batches.data?.data || []).map((b) => ({ value: String(b.id), label: b.name }))]} />
      </div>
      {error && <p className="field__error" role="alert">{error}</p>}
    </Modal>
  );
}

const SOCIAL = ['website', 'youtube', 'facebook', 'instagram', 'linkedin'];

// Fees are stored per course; this card edits them all from the public profile page.
// Saved together with the profile: the page's one Save button calls ref.save().
const CourseFeesCard = forwardRef(function CourseFeesCard(_props, ref) {
  const { t } = useTranslation();
  const qc = useQueryClient();
  const toast = useToast();
  const q = useQuery({ queryKey: ['teacher', 'courses'], queryFn: () => api.get('/teacher/courses') });
  const courses = q.data?.data || [];
  const [fees, setFees] = useState({});
  const feeOf = (c) => fees[c.id] ?? c.feeDisplay ?? '';
  const save = useMutation({
    mutationFn: async () => {
      const changed = courses.filter((c) => fees[c.id] !== undefined && fees[c.id].trim() !== (c.feeDisplay || ''));
      for (const c of changed) await api.put(`/teacher/courses/${c.id}`, toCourseInput({ ...c, feeDisplay: fees[c.id].trim() }));
      return changed.length;
    },
    onSuccess: (n) => {
      if (!n) return;
      setFees({});
      qc.invalidateQueries({ queryKey: ['teacher', 'courses'] });
    },
  });
  useImperativeHandle(ref, () => ({ save: () => save.mutateAsync() }));
  let body;
  if (q.isLoading) body = <Spinner label={t('common.loading')} />;
  else if (courses.length === 0) body = <EmptyState title={t('profile.noCourses')} />;
  else {
    body = (
      <>
        <div className="grid grid--2">
          {courses.map((c) => (
            <Input key={c.id} label={c.title} value={feeOf(c)} maxLength={60} placeholder={t('profile.feePlaceholder')}
              onChange={(e) => setFees((x) => ({ ...x, [c.id]: e.target.value }))} />
          ))}
        </div>
      </>
    );
  }
  return (
    <Card title={t('profile.fees')}>
      <p className="muted">{t('courses.feeHint')}</p>
      {body}
    </Card>
  );
});

export function ProfilePage() {
  const { t } = useTranslation();
  const toast = useToast();
  const q = useQuery({ queryKey: ['teacher', 'profile'], queryFn: () => api.get('/teacher/profile') });
  const [f, setF] = useState(null);
  const [photoError, setPhotoError] = useState('');
  const feesRef = useRef(null);
  const photoInput = useRef(null);
  useEffect(() => {
    if (q.data && !f) setF({ ...q.data.data, socialLinks: q.data.data.socialLinks || {} });
  }, [q.data, f]);
  const save = useMutation({
    mutationFn: async () => {
      await api.put('/teacher/profile', { ...f, experienceYears: f.experienceYears === '' ? null : f.experienceYears });
      await feesRef.current?.save();
    },
    onSuccess: () => toast.show({ message: t('common.saved') }),
    onError: (e) => toast.show({ kind: 'error', message: e.message }),
  });
  if (!f) return <Spinner label={t('common.loading')} />;
  const set = (k) => (e) => setF((x) => ({ ...x, [k]: e.target.value }));
  const onPhoto = async (file) => {
    setPhotoError('');
    try {
      const r = await uploadSmall('photo', file);
      setF((x) => ({ ...x, photoKey: r.key, photoUrl: r.url }));
    } catch (e) {
      setPhotoError(e.message);
    }
  };
  return (
    <div className="stack">
      <form className="stack" onSubmit={(e) => { e.preventDefault(); save.mutate(); }} noValidate>
        <PageHeader title={t('nav.profile')} subtitle={t('profile.subtitle')} />
        <section className="phero">
          <div className="phero__banner" />
          <div className="phero__body">
            <button type="button" className="phero__photo" aria-label={t('teacherReg.photo')} onClick={() => photoInput.current.click()}>
              {f.photoUrl
                ? <img src={fileUrl(f.photoUrl)} alt="" className="phero__avatar" />
                : <span className="phero__avatar phero__avatar--initials" aria-hidden="true">{(f.name || '?').trim().split(/\s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase()}</span>}
              <span className="phero__cam" aria-hidden="true"><Icon name="plus" size={16} /></span>
            </button>
            <input ref={photoInput} type="file" accept="image/jpeg,image/png,image/webp" hidden onChange={(e) => { const file = e.target.files[0]; if (file) onPhoto(file); e.target.value = ''; }} />
            <div className="phero__text">
              <h2 className="phero__name">{f.name}</h2>
              <p className="phero__sub">{[f.qualification, f.experienceYears ? t('teacherRequests.years', { n: f.experienceYears }) : ''].filter(Boolean).join(' · ')}</p>
              {f.languages && <p className="phero__meta"><Icon name="globe" size={16} />{f.languages}</p>}
              <div className="phero__chips">
                {(f.subjects || '').split(/,(?![^(]*\))/).map((x) => x.trim()).filter(Boolean).map((x) => <span key={x} className="badge badge--info">{x}</span>)}
              </div>
            </div>
            {f.publicSlug && <Link className="btn btn--compact btn--md" to={`/teachers/${f.publicSlug}`} target="_blank"><span className="btn__label">{t('profile.view')}</span></Link>}
          </div>
        </section>
        <div className="pform">
        <Card title={t('profile.about')}>
          <div className="grid grid--2">
            <Input label={t('common.name')} value={f.name} onChange={set('name')} required />
            <Input label={t('common.email')} type="email" value={f.email || ''} onChange={set('email')} />
            <Input label={t('profile.subjects')} value={f.subjects || ''} onChange={set('subjects')} hint={t('profile.subjectsHint')} />
            <Input label={t('teacherReg.experience')} type="number" min="0" max="60" value={f.experienceYears ?? ''} onChange={set('experienceYears')} />
            <Input label={t('teacherReg.qualification')} value={f.qualification || ''} onChange={set('qualification')} />
            <Input label={t('profile.languages')} value={f.languages || ''} onChange={set('languages')} hint={t('profile.languagesHint')} />
          </div>
          <Textarea label={t('profile.bio')} value={f.bio || ''} onChange={set('bio')} rows={5} />
          {photoError && <p className="field__error" role="alert">{photoError}</p>}
        </Card>
        <Card title={t('profile.publicPage')}>
          <Input label={t('profile.slug')} value={f.publicSlug || ''} onChange={set('publicSlug')} hint={t('profile.slugHint')} />
          <Input label={t('profile.introVideo')} value={f.introVideoUrl || ''} onChange={set('introVideoUrl')} placeholder="https://" />
          <div className="grid grid--2">
            {SOCIAL.map((k) => (
              <Input key={k} label={t(`profile.social.${k}`)} value={f.socialLinks[k] || ''} placeholder="https://"
                onChange={(e) => setF((x) => ({ ...x, socialLinks: { ...x.socialLinks, [k]: e.target.value } }))} />
            ))}
          </div>
        </Card>
        </div>
        <CourseFeesCard ref={feesRef} />
        <div className="save-bar"><Button type="submit" loading={save.isPending}>{t('common.save')}</Button></div>
      </form>
    </div>
  );
}
