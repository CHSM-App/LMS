import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api, fileUrl } from '../../../api/client';
import { Button, Input, Modal, PageHeader, Select, StatusBadge, Textarea, useToast } from '../../../components';
import { formatDate } from '../../../utils/format';
import { Icon } from '../../../components/Icon';

export const LANGUAGE_OPTIONS = (t) => ['en', 'mr', 'hi', 'other'].map((v) => ({ value: v, label: t(`courses.lang.${v}`) }));

function NewCourseDialog({ onClose }) {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const [f, setF] = useState({ title: '', subject: '', language: 'mr', description: '' });
  const [errors, setErrors] = useState({});
  const m = useMutation({
    mutationFn: () => api.post('/teacher/courses', f),
    onSuccess: (r) => navigate(`/teacher/courses/${r.data.id}`),
    onError: (e) => setErrors({ server: e.message }),
  });
  const submit = () => {
    const e = {};
    ['title', 'subject', 'description'].forEach((k) => { if (!f[k].trim()) e[k] = t('validation.required'); });
    setErrors(e);
    if (!Object.keys(e).length) m.mutate();
  };
  const set = (k) => (e) => setF((x) => ({ ...x, [k]: e.target.value }));
  return (
    <Modal open title={t('courses.new')} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={m.isPending} onClick={submit}>{t('courses.createDraft')}</Button></>}>
      <Input label={t('courses.title')} value={f.title} onChange={set('title')} error={errors.title} required />
      <Input label={t('courses.subject')} value={f.subject} onChange={set('subject')} error={errors.subject} required />
      <Select label={t('courses.language')} value={f.language} onChange={set('language')} options={LANGUAGE_OPTIONS(t)} required />
      <Textarea label={t('courses.description')} value={f.description} onChange={set('description')} error={errors.description} required />
      {errors.server && <p className="field__error" role="alert">{errors.server}</p>}
    </Modal>
  );
}

function StatTile({ label, value, icon, tone }) {
  return (
    <div className={`stat-tile stat-tile--icon stat-tile--${tone}`}>
      <span className="stat-tile__icon" aria-hidden="true"><Icon name={icon} size={22} /></span>
      <div className="stat-tile__body">
        <span className="stat-tile__value">{value}</span>
        <span className="stat-tile__label">{label}</span>
      </div>
    </div>
  );
}

export default function CoursesPage() {
  const { t, i18n } = useTranslation();
  const [creating, setCreating] = useState(false);
  const [filter, setFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [deleting, setDeleting] = useState(null);
  const qc = useQueryClient();
  const toast = useToast();
  const del = useMutation({
    mutationFn: (c) => api.del(`/teacher/courses/${c.id}`),
    onSuccess: () => { toast.show({ message: t('courses.deleted') }); setDeleting(null); qc.invalidateQueries({ queryKey: ['teacher'] }); },
    onError: (e) => { setDeleting(null); toast.show({ kind: 'error', message: e.message }); },
  });
  const q =useQuery({ queryKey: ['teacher', 'courses'], queryFn: () => api.get('/teacher/courses') });
  const all = q.data?.data || [];
  const published = all.filter((c) => c.status === 'published').length;
  const lessons = all.reduce((n, c) => n + (c.contentCount || 0), 0);
  const needle = search.trim().toLowerCase();
  const shown = all.filter((c) => (filter === 'all' || c.status === filter)
    && (!needle || `${c.title} ${c.subject}`.toLowerCase().includes(needle)));
  const tabs = [['all', t('courses.filterAll')], ['published', t('status.published')], ['draft', t('status.draft')]];

  return (
    <>
      <PageHeader title={t('nav.courses')} subtitle={t('courses.subtitle')} actions={<Button onClick={() => setCreating(true)}>{t('courses.new')}</Button>} />
      {q.isLoading && <p role="status" className="muted">{t('common.loading', { defaultValue: 'Loading…' })}</p>}
      {q.error && (
        <div className="empty" role="alert">
          <p className="empty__title">{q.error.message}</p>
          <Button variant="secondary" onClick={q.refetch}>{t('common.retry', { defaultValue: 'Retry' })}</Button>
        </div>
      )}
      {!q.isLoading && !q.error && all.length === 0 && (
        <div className="empty">
          <p className="empty__title">{t('courses.empty')}</p>
          <Button onClick={() => setCreating(true)}>{t('courses.new')}</Button>
        </div>
      )}
      {all.length > 0 && (
        <>
          <div className="stat-row">
            <StatTile icon="book" tone="blue" label={t('courses.stats.total')} value={all.length} />
            <StatTile icon="check" tone="lime" label={t('courses.stats.published')} value={published} />
            <StatTile icon="clipboard" tone="orange" label={t('courses.stats.drafts')} value={all.length - published} />
            <StatTile icon="video" tone="blue" label={t('courses.stats.lessons')} value={lessons} />
          </div>
          <div className="course-toolbar">
            <div className="course-toolbar__tabs" role="group" aria-label={t('common.status')}>
              {tabs.map(([k, label]) => (
                <button key={k} type="button" className="filter-pill" aria-pressed={filter === k} onClick={() => setFilter(k)}>{label}</button>
              ))}
            </div>
            <label className="course-toolbar__searchwrap">
              <Icon name="search" size={18} className="course-toolbar__searchicon" />
              <input type="search" className="course-toolbar__search" value={search} onChange={(e) => setSearch(e.target.value)} placeholder={t('courses.search')} aria-label={t('courses.search')} />
            </label>
          </div>
          {shown.length === 0 ? <div className="empty"><p className="empty__title">{t('courses.noMatch')}</p></div> : (
            <ul className="course-rows">
              {shown.map((c) => (
                <li key={c.id} className="course-row">
                  <Link to={`/teacher/courses/${c.id}`} className="course-row__thumb" tabIndex={-1} aria-hidden="true">
                    {c.thumbnailUrl
                      ? <img src={fileUrl(c.thumbnailUrl)} alt="" />
                      : <span className="course-row__initial">{(c.title || '?').charAt(0).toUpperCase()}</span>}
                  </Link>
                  <div className="course-row__body">
                    <div className="course-row__top">
                      <Link to={`/teacher/courses/${c.id}`} className="course-link course-row__title">{c.title}</Link>
                      <StatusBadge status={c.status} />
                    </div>
                    <p className="course-row__meta">
                      <span>{c.subject}</span><span>{t(`courses.lang.${c.language}`)}</span>
                      <span className="course-row__lessons"><Icon name="video" size={14} /> {c.contentCount || 0} {t('courses.lessons')}</span>
                      <span>{t('courses.updated')} {formatDate(c.updatedAt, i18n.language)}</span>
                    </p>
                  </div>
                  <div className="course-row__actions">
                    <Link to={`/teacher/courses/${c.id}`} className="btn btn--secondary btn--sm"><span className="btn__label">{t('common.edit')}</span></Link>
                    <Button variant="ghost" size="sm" className="btn-delete" aria-label={`${t('courses.deleteCourse')}: ${c.title}`} title={t('courses.deleteCourse')} onClick={() => setDeleting(c)}><Icon name="trash" size={18} /></Button>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </>
      )}
      {creating && <NewCourseDialog onClose={() => setCreating(false)} />}
      {deleting && (
        <Modal open title={t('courses.deleteTitle')} onClose={() => setDeleting(null)}
          footer={<><Button variant="secondary" onClick={() => setDeleting(null)}>{t('common.cancel')}</Button><Button variant="danger" loading={del.isPending} onClick={() => del.mutate(deleting)}>{t('common.delete')}</Button></>}>
          <p>{t('courses.deleteBody', { title: deleting.title })}</p>
        </Modal>
      )}
    </>
  );
}
