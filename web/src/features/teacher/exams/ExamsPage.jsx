import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../../api/client';
import { Button, EmptyState, PageHeader, StatusBadge, Table } from '../../../components';
import { Icon } from '../../../components/Icon';
import { useCourseModules } from './useCourseModules';

const initials = (name) => (name || '?').trim().split(/s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase();
const tone = (pct) => (pct >= 75 ? 'good' : pct >= 50 ? 'mid' : 'low');

function PctCell({ pct, strong }) {
  if (pct === null || pct === undefined) return <span className="person__sub">—</span>;
  return (
    <div className={`attbar${strong ? ' attbar--total' : ''}`}>
      <strong>{pct}%</strong>
      <div className="attbar__track" role="progressbar" aria-valuemin={0} aria-valuemax={100} aria-valuenow={pct}><div className={`attbar__fill attbar__fill--${tone(pct)}`} style={{ width: `${Math.min(pct, 100)}%` }} /></div>
    </div>
  );
}

function Tile({ icon, tone: tn, value, label }) {
  return (
    <div className={`stat-tile stat-tile--icon stat-tile--${tn}`}>
      <span className="stat-tile__icon" aria-hidden="true"><Icon name={icon} size={22} /></span>
      <div className="stat-tile__body"><span className="stat-tile__value">{value}</span><span className="stat-tile__label">{label}</span></div>
    </div>
  );
}

export default function ExamsPage() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const [courseId, setCourseId] = useState('');
  const [tab, setTab] = useState('exams');
  const { courses } = useCourseModules('');
  useEffect(() => { if (!courseId && courses.length) setCourseId(String(courses[0].id)); }, [courses, courseId]); // start on the first course
  const exams = useQuery({ queryKey: ['teacher', 'exams', courseId], queryFn: () => api.get(`/teacher/courses/${courseId}/exams`), enabled: !!courseId });
  const finals = useQuery({ queryKey: ['teacher', 'finals', courseId], queryFn: () => api.get(`/teacher/courses/${courseId}/final-results`), enabled: !!courseId && tab === 'final' });

  return (
    <>
      <PageHeader
        title={t('nav.exams')}
        subtitle={t('examList.subtitle')}
        actions={courseId && <Button onClick={() => navigate(`/teacher/exams/new?course=${courseId}`)}>{t('examList.new')}</Button>}
      />
      <div className="exam-toolbar">
        <div className="tabs-pill" role="tablist">
          <button type="button" role="tab" className={`tabs-pill__tab${tab === 'exams' ? ' is-on' : ''}`} aria-selected={tab === 'exams'} onClick={() => setTab('exams')}>{t('nav.exams')}</button>
          <button type="button" role="tab" className={`tabs-pill__tab${tab === 'final' ? ' is-on' : ''}`} aria-selected={tab === 'final'} onClick={() => setTab('final')}>{t('examList.finalResults')}</button>
        </div>
        <label className="exam-toolbar__course">
          <Icon name="book" size={18} />
          <select className="input input--select" aria-label={t('nav.courses')} value={courseId} onChange={(e) => setCourseId(e.target.value)}>
            <option value="" disabled>{t('questions.chooseCourse')}</option>
            {courses.map((c) => <option key={c.id} value={String(c.id)}>{c.title}</option>)}
          </select>
        </label>
      </div>
      {!courseId && <EmptyState title={t('examList.pickCourse')} />}
      {courseId && (
        <>
          {tab === 'exams' && (
            <>
              {exams.isLoading && <p role="status" className="muted">{t('common.loading')}</p>}
              {exams.error && <p className="field__error" role="alert">{exams.error.message}</p>}
              {exams.data && exams.data.data.length === 0 && <EmptyState title={t('examList.empty')} />}
              <ul className="course-rows">
                {exams.data?.data.map((e) => (
                  <li key={e.id} className="course-row">
                    <span className="exam-ico" aria-hidden="true"><Icon name="clipboard" size={22} /></span>
                    <div className="course-row__body">
                      <div className="course-row__top">
                        <Link to={`/teacher/exams/${e.id}`} className="course-link course-row__title">{e.title}</Link>
                        <StatusBadge status={e.status} />
                      </div>
                      <p className="course-row__meta">
                        <span>{t(`examBuilder.categories.${e.category}`)}</span>
                        <span>{t(`examBuilder.modes.${e.mode}`)}</span>
                        <span className="course-row__lessons">{t('examBuilder.weightage')}: {e.weightage}%</span>
                      </p>
                    </div>
                    <div className="exam-attempts"><strong>{e.attemptCount}</strong><span>{t('examList.attempts')}</span></div>
                    <div className="course-row__actions">
                      {e.status === 'published' && <Link to={`/teacher/exams/${e.id}/results`} className="btn btn--secondary btn--sm"><span className="btn__label">{t('examList.results')}</span></Link>}
                      <Link to={`/teacher/exams/${e.id}`} className="btn btn--ghost btn--sm"><span className="btn__label">{t('common.edit')}</span></Link>
                    </div>
                  </li>
                ))}
              </ul>
            </>
          )}
          {tab === 'final' && (
            <>
              {finals.data && finals.data.data.length > 0 && (
                <div className="stat-row">
                  <Tile icon="users" tone="blue" value={finals.data.data.length} label={t('examList.students')} />
                  <Tile icon="check" tone="lime" value={finals.data.data.filter((r) => r.passed).length} label={t('examList.passed')} />
                  <Tile icon="chart" tone="orange" value={`${Math.round(finals.data.data.reduce((n, r) => n + r.weightedPct, 0) / finals.data.data.length)}%`} label={t('examList.average')} />
                </div>
              )}
              <div className="course-list">
                <Table
                  loading={finals.isLoading}
                  error={finals.error?.message}
                  rows={finals.data?.data}
                  rowKey={(r) => r.studentPublicId}
                  empty={t('examList.noFinal')}
                  columns={[
                    { key: 'studentName', header: t('common.name'), render: (r) => (
                      <div className="person"><span className="person__avatar" aria-hidden="true">{initials(r.studentName)}</span><span className="person__name">{r.studentName}</span></div>
                    ) },
                    ...(finals.data?.data[0]?.exams || []).map((x, i) => ({ key: `e${x.examId}`, header: `${t(`examBuilder.categories.${x.category}`)} (${x.weightage}%)`, render: (r) => <PctCell pct={r.exams[i].attempted ? r.exams[i].pct : null} /> })),
                    { key: 'weightedPct', header: t('examList.weighted'), render: (r) => <PctCell pct={r.weightedPct} strong /> },
                    { key: 'passed', header: t('examList.result'), render: (r) => <StatusBadge status={r.passed ? 'approved' : 'rejected'} /> },
                  ]}
                />
              </div>
            </>
          )}
        </>
      )}
    </>
  );
}
