import { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api, fileUrl } from '../../api/client';
import { Button, Card, EmptyState, Modal, Spinner, VideoFrame } from '../../components';
import { Icon } from '../../components/Icon';
import { Markdown } from '../../components/Markdown';
import { formatDate } from '../../utils/format';
import { LiveDemoForm } from './LiveDemoForm';
import { useBrowsePaths } from './browsePaths';
import { useMyEnrollments } from './useMyEnrollments';

// What the student can do next depends on where they stand with this course (Udemy/Coursera show the same:
// "Go to course" when joined, a waiting state when requested, never a second "Enroll").
function EnrollAction({ mine, course, paths }) {
  const { t } = useTranslation();
  const status = mine?.status;
  if (status === 'enrolled') {
    return (
      <>
        <p className="muted course-details__state">{t('courseDetails.enrolledNote')}</p>
        <Link className="btn btn--primary btn--block" to={`/student/courses/${mine.courseId}`}><span className="btn__label">{t('courseDetails.goToCourse')}</span></Link>
      </>
    );
  }
  if (status === 'pending') {
    return (
      <div className="course-details__state">
        <strong>{t('courseDetails.pendingTitle')}</strong>
        <p className="muted">{t('courseDetails.pendingNote', { teacher: mine.teacher || course.teacher.name })}</p>
      </div>
    );
  }
  if (status === 'blocked') return <p className="muted course-details__state">{t('courseDetails.blockedNote')}</p>;
  return (
    <>
      {status === 'rejected' && (
        <p className="muted course-details__state">
          {mine.rejectReason ? t('courseDetails.rejectedNote', { reason: mine.rejectReason }) : t('courseDetails.rejectedNoReason')}
        </p>
      )}
      <Link className="btn btn--compact btn--block" to={paths.enroll(course.slug)}>
        <span className="btn__label">{status === 'rejected' ? t('courseDetails.enrollAgain') : t('courseDetails.enroll')}</span>
      </Link>
    </>
  );
}

export default function CourseDetailsPage() {
  const { slug } = useParams();
  const { t, i18n } = useTranslation();
  const [demoOpen, setDemoOpen] = useState(false);
  const paths = useBrowsePaths();
  const navigate = useNavigate();
  const mine = useMyEnrollments().bySlug[slug];
  const q = useQuery({ queryKey: ['public', 'course', slug], queryFn: () => api.get(`/public/courses/${slug}`) });
  const c = q.data?.data;
  const lessonCount = (c?.curriculum || []).reduce((n, s) => n + s.modules.reduce((m, x) => m + x.contents.length, 0), 0);

  useEffect(() => {
    if (!c) return;
    document.title = `${c.title} — ${c.teacher.name}`;
    const meta = document.querySelector('meta[name="description"]');
    if (meta) meta.setAttribute('content', String(c.description).slice(0, 155));
  }, [c]);

  if (q.isLoading) return <Spinner label={t('common.loading')} />;
  if (q.error) return <EmptyState title={q.error.status === 404 ? t('courseDetails.notFound') : q.error.message} action={{ label: t('courseDetails.browse'), onClick: () => navigate(paths.list) }} />;

  return (
    <div className={paths.inStudent ? 'course-details' : 'container course-details'}>
      <nav className="crumbs" aria-label={t('courseDetails.breadcrumb')}>
        <Link to={paths.list} className="crumbs__back"><Icon name="arrowLeft" size={16} /><span>{t('courseDetails.browse')}</span></Link>
        <Icon name="chevronRight" size={14} className="crumbs__sep" />
        <span>{c.subject}</span>
        <Icon name="chevronRight" size={14} className="crumbs__sep" />
        <span className="crumbs__current" aria-current="page">{c.title}</span>
      </nav>
      <header className="course-hero">
        <span className="course-hero__subject">{c.subject}</span>
        <h1 className="course-hero__title">{c.title}</h1>
        <div className="course-hero__teacher">
          {c.teacher.photoUrl
            ? <img src={fileUrl(c.teacher.photoUrl)} alt="" className="course-card__avatar" />
            : <span className="course-card__avatar course-card__avatar--initial" aria-hidden="true">{(c.teacher.name || '?').trim().charAt(0).toUpperCase()}</span>}
          <span>{c.teacher.name}</span>
        </div>
        <ul className="course-hero__facts">
          <li><Icon name="globe" size={16} /> {t(`courses.lang.${c.language}`)}</li>
          <li><Icon name="video" size={16} /> {lessonCount} {t('courses.lessons')}</li>
          {c.durationText && <li><Icon name="clock" size={16} /> {c.durationText}</li>}
          <li><Icon name="check" size={16} /> {t('home.freeDemo')}</li>
        </ul>
      </header>
      <div className="course-details__main stack">
        <div className="grid grid--2">
          {c.demoVideos.map((v, i) => (
            <figure key={v.url} className="demo-video">
              <VideoFrame source={v.source} url={v.source === 'upload' ? fileUrl(v.url) : v.url} title={t('courseDetails.demo', { n: i + 1 })} />
              <figcaption className="muted">{t('courseDetails.demo', { n: i + 1 })}</figcaption>
            </figure>
          ))}
        </div>
        <Card title={t('courseDetails.about')}>
          <Markdown source={c.description} />
        </Card>
        <Card title={t('courseDetails.curriculum')}>
          {c.curriculum.length === 0 && <p className="muted">{t('courseDetails.noCurriculum')}</p>}
          {c.curriculum.map((s) => (
            <details key={s.name} className="accordion" open>
              <summary>{s.name}</summary>
              {s.modules.map((m) => (
                <div key={m.name} className="accordion__module">
                  <strong>{m.name}</strong>
                  <ul>
                    {m.contents.map((x) => (
                      <li key={`${m.name}-${x.title}`}>
                        {t(`curriculum.types.${x.type}`)}: {x.title}{' '}
                        {x.previewUrl && <a href={x.previewUrl.startsWith('/api') ? fileUrl(x.previewUrl) : x.previewUrl} target="_blank" rel="noreferrer">{t('courseDetails.preview')}</a>}
                      </li>
                    ))}
                  </ul>
                </div>
              ))}
            </details>
          ))}
        </Card>
      </div>
      <aside className="course-details__side stack">
        <Card accent>
          {c.feeDisplay && <p className="course-details__fee">{c.feeDisplay}</p>}
          <p className="muted">{t('courseDetails.noPayment')}</p>
          <div className="stack" style={{ gap: 'var(--space-2)' }}>
            {mine?.status !== 'enrolled' && <Button block onClick={() => setDemoOpen(true)}>{t('courseDetails.bookDemo')}</Button>}
            <EnrollAction mine={mine} course={c} paths={paths} />
          </div>
          {c.batches.length > 0 && (
            <>
              <h3 style={{ marginTop: 'var(--space-4)' }}>{t('courseDetails.batches')}</h3>
              <ul>{c.batches.map((b) => <li key={b.name}>{b.name}{b.timingText ? ` — ${b.timingText}` : ''} <span className="muted">({t('courseDetails.starts', { date: formatDate(b.startDate, i18n.language) })})</span></li>)}</ul>
            </>
          )}
        </Card>
        <Card title={t('courseDetails.teacher')}>
          <div className="row">
            {c.teacher.photoUrl && <img src={fileUrl(c.teacher.photoUrl)} alt="" className="avatar-sm" />}
            <div>
              <strong>{c.teacher.name}</strong>
              {c.teacher.experienceYears != null && <p className="muted" style={{ margin: 0 }}>{t('teacherRequests.years', { n: c.teacher.experienceYears })}</p>}
            </div>
          </div>
          {c.teacher.bio && <p>{c.teacher.bio.replace(/<[^>]+>/g, '')}</p>}
          {c.teacher.slug && <Link to={paths.teacher(c.teacher.slug)}>{t('courseDetails.moreFromTeacher')}</Link>}
        </Card>
      </aside>
      <Modal open={demoOpen} size="xl" flush title={t('courseDetails.bookDemoTitle', { course: c.title })} onClose={() => setDemoOpen(false)}>
        {demoOpen && <LiveDemoForm courseSlug={c.slug} courseTitle={c.title} />}
      </Modal>
    </div>
  );
}
